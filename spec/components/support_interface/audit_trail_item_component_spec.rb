require 'rails_helper'

RSpec.describe SupportInterface::AuditTrailItemComponent do
  include Rails.application.routes.url_helpers

  let(:candidate) { build(:candidate, email_address: 'bob@example.com') }
  let(:vendor_api_user) { build(:vendor_api_user, email_address: 'alice@example.com') }
  let(:provider_user) { ProviderUser.new(email_address: 'jim@example.com', dfe_sign_in_uid: 'abc') }
  let(:support_user) { SupportUser.new(email_address: 'alice@support.com', dfe_sign_in_uid: 'alice') }
  let(:discarded_support_user) do
    SupportUser.new(email_address: 'discarded@support.com', dfe_sign_in_uid: 'alice', discarded_at: Time.zone.now)
  end
  let(:audit) do
    Audited::Audit.new(
      user: candidate,
      action:,
      auditable_type: 'ApplicationForm',
      created_at: Time.zone.local(2019, 10, 1, 12, 10, 0),
      audited_changes:,
    )
  end
  let(:audited_changes) { {} }
  let(:action) { 'update' }
  let(:render_result) { render_inline(described_class.new(audit:)) }

  subject(:component) { described_class.new(audit:) }

  it 'renders an update application form audit record' do
    expect(render_result.text).to include('1 October 2019 12:10')
    expect(render_result.text).to include('Update Application Form')
    expect(render_result.text).to include('bob@example.com (Candidate)')
  end

  it 'renders an update application form audit record with a Vendor API user' do
    audit.user = vendor_api_user
    audit.action = 'update'
    expect(render_result.text).to include('1 October 2019 12:10')
    expect(render_result.text).to include('Update Application Form')
    expect(render_result.text).to include('alice@example.com (Vendor API)')
  end

  it 'renders comment-only update on application form audit record with a Vendor API user' do
    audit.user = vendor_api_user
    audit.action = 'update'
    audit.comment = 'some comment'
    expect(render_result.text).to include('1 October 2019 12:10')
    expect(render_result.text).to include('Comment on Application Form')
    expect(render_result.text).to include('some comment')
    expect(render_result.text).to include('alice@example.com (Vendor API)')
  end

  it 'renders an update on application form audit record with a Support User' do
    audit.user = support_user
    audit.action = 'update'
    expect(render_result.text).to include('1 October 2019 12:10')
    expect(render_result.text).to include('Update Application Form')
    expect(render_result.text).to include('alice@support.com (Support user)')
  end

  it 'renders an update on application form audit record with a discarded Support User' do
    audit.user = discarded_support_user
    audit.action = 'update'
    expect(render_result.text).to include('1 October 2019 12:10')
    expect(render_result.text).to include('Update Application Form')
    expect(render_result.text).to include('discarded@support.com (Support user)')
  end

  it 'renders an update on application form audit record with a Provider User' do
    audit.user = provider_user
    audit.action = 'update'
    expect(render_result.text).to include('1 October 2019 12:10')
    expect(render_result.text).to include('Update Application Form')
    expect(render_result.text).to include('jim@example.com (Provider user)')
  end

  it 'renders an update on application form audit record with a referee' do
    audit.user = build(:reference, name: 'Harry', email_address: 'harry@hogwarts.edu')
    audit.action = 'update'
    expect(render_result.text).to include('Harry - harry@hogwarts.edu (Referee)')
  end

  it 'renders an update on application form audit record with a deleted referee' do
    audit.user_type = 'ApplicationReference'
    audit.user_id = 412563789101
    audit.action = 'update'

    expect(render_result.text).to include('Deleted referee')
  end

  it 'renders an update application form audit record with the username (rather than a persistent model)' do
    audit.user = nil
    audit.username = 'SYSTEM'
    audit.action = 'update'
    expect(render_result.text).to include('Update Application Form')
    expect(render_result.text).to include('SYSTEM')
  end

  it 'renders an update application form audit record without a user' do
    audit.user = nil
    audit.action = 'update'
    expect(render_result.text).to include('Update Application Form')
    expect(render_result.text).to include('(Unknown User)')
  end

  context 'the audited item is a ProviderPermissions record' do
    # let! these so we do not wastefully create audits we do not care about
    # in the body of the spec
    let!(:provider) { create(:provider, name: 'The School of Roke') }
    let!(:user) { create(:provider_user) }

    it 'provides a meaningful label for "create"', :with_audited do
      permissions = ProviderPermissions.create(
        provider:,
        provider_user: user,
      )

      rendered_component = render_inline(described_class.new(audit: permissions.audits.last))
      expect(rendered_component.text).to include('Access granted for The School of Roke')
    end

    it 'provides a meaningful label for "update"', :with_audited do
      permissions = ProviderPermissions.create(
        provider:,
        provider_user: user,
      )

      permissions.manage_users = !permissions.manage_users
      permissions.save

      rendered_component = render_inline(described_class.new(audit: permissions.audits.last))
      expect(rendered_component.text).to include('Permissions changed for The School of Roke')
    end

    it 'provides a meaningful label for "update", even when the original record was destroyed', :with_audited do
      permissions = ProviderPermissions.create(
        provider:,
        provider_user: user,
      )

      permissions.manage_users = !permissions.manage_users
      permissions.save

      permissions.destroy

      rendered_component = render_inline(
        described_class.new(audit: permissions.audits.find_by(action: 'update')),
      )
      expect(rendered_component.text).to include('Permissions changed for The School of Roke')
    end

    it 'renders a label for "update" even when the provider cannot be found', :with_audited do
      permissions = ProviderPermissions.create(
        provider:,
        provider_user: user,
      )

      permissions.manage_users = !permissions.manage_users
      permissions.save

      permissions.destroy # no provider available from permissions record
      permissions.audits.find_by(action: 'create').destroy # no creation record to fall back to

      rendered_component = render_inline(
        described_class.new(audit: permissions.audits.find_by(action: 'update')),
      )
      expect(rendered_component.text).to include('Permissions changed for a provider')
    end

    it 'provides a meaningful label for "destroy"', :with_audited do
      permissions = ProviderPermissions.create(
        provider:,
        provider_user: user,
      )

      permissions.destroy

      rendered_component = render_inline(described_class.new(audit: permissions.audits.last))
      expect(rendered_component.text).to include('Access revoked for The School of Roke')
    end
  end

  context 'the audited item is a ProviderRelationshipPermissions record' do
    let!(:training_provider) { create(:provider, name: 'A') }
    let!(:ratifying_provider) { create(:provider, name: 'B') }

    it 'provides a meaningful label for "create"', :with_audited do
      permissions = ProviderRelationshipPermissions.create(
        training_provider_id: training_provider.id,
        ratifying_provider_id: ratifying_provider.id,
        training_provider_can_make_decisions: true,
        ratifying_provider_can_view_safeguarding_information: true,
      )
      rendered_component = render_inline(described_class.new(audit: permissions.audits.last))
      expect(rendered_component.text).to include('Permission relationship between training provider A and ratifying provider B created')
    end

    it 'provides a meaningful label for "update"', :with_audited do
      permissions = ProviderRelationshipPermissions.create(
        training_provider_id: training_provider.id,
        ratifying_provider_id: ratifying_provider.id,
        training_provider_can_make_decisions: true,
        ratifying_provider_can_view_safeguarding_information: true,
      )

      permissions.update!(
        training_provider_can_make_decisions: false,
        ratifying_provider_can_make_decisions: true,
      )
      rendered_component = render_inline(described_class.new(audit: permissions.audits.last))
      expect(rendered_component.text).to include('Permission relationship between training provider A and ratifying provider B changed')
    end
  end

  context 'when the audited item is an ApplicationForm record, with safeguarding issues changes', :with_audited do
    let(:application_form) { create(:application_form, :with_safeguarding_issues_disclosed) }
    let(:audit) { application_form.audits.last }

    context 'when the application form is created with safeguarding issues' do
      it 'renders only the link to view safeguarding issues' do
        rendered_component = render_inline(described_class.new(audit:))
        expect(rendered_component.text).to include('safeguarding_issues')
        expect(rendered_component.text).to include('View safeguarding declaration')
        expect(rendered_component).to have_link(
          'View safeguarding declaration',
          href: support_interface_application_form_safeguarding_issues_interruption_path(application_form_id: application_form.id),
        )
        expect(rendered_component.text).not_to include(application_form.safeguarding_issues)
      end
    end

    context 'when the application form is updated with safeguarding issues, from nil' do
      let(:application_form) { create(:application_form) }

      before do
        application_form.update!(safeguarding_issues: 'Updated safeguarding issues')
      end

      it 'renders only the link to view safeguarding issues' do
        rendered_component = render_inline(described_class.new(audit:))
        expect(rendered_component.text).to include('safeguarding_issues')
        expect(rendered_component.text).to include('nil')
        expect(rendered_component.text).to include('→')
        expect(rendered_component.text).to include('View safeguarding declaration')
        expect(rendered_component).to have_link(
          'View safeguarding declaration',
          href: support_interface_application_form_safeguarding_issues_interruption_path(application_form_id: application_form.id),
        )
        expect(rendered_component.text).not_to include(application_form.safeguarding_issues)
      end
    end

    context 'when the application form is updated with safeguarding issues' do
      let(:application_form) { create(:application_form, :with_safeguarding_issues_disclosed) }

      before do
        application_form.update!(safeguarding_issues: 'Updated safeguarding issues')
      end

      it 'renders only the link to view safeguarding issues' do
        rendered_component = render_inline(described_class.new(audit:))
        expect(rendered_component.text).to include('safeguarding_issues')
        expect(rendered_component.text).to include('[REDACTED]')
        expect(rendered_component.text).to include('→')
        expect(rendered_component.text).to include('View safeguarding declaration')
        expect(rendered_component).to have_link(
          'View safeguarding declaration',
          href: support_interface_application_form_safeguarding_issues_interruption_path(application_form_id: application_form.id),
        )
        expect(rendered_component.text).not_to include(application_form.safeguarding_issues)
      end
    end
  end
end
