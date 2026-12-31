require 'rails_helper'

RSpec.describe SupportInterface::SafeguardingReviewComponent do
  include Rails.application.routes.url_helpers

  subject(:component) { described_class.new(application_form:) }

  let(:support_user) { create(:support_user) }

  context 'when the candidate has declared safeguarding issues' do
    let(:application_form) { create(:application_form, :with_safeguarding_issues_disclosed) }

    it 'displays the safeguarding declaration' do
      result = render_inline(component)

      expect(result.text).to include('Do you want to share any safeguarding issues?')
      expect(result.text).to include('Yes')
      expect(result.text).to include('Relevant information')
      expect(result.text).to include(application_form.safeguarding_issues)
    end
  end

  context 'when the candidate has not declared safeguarding issues' do
    let(:application_form) { create(:application_form, safeguarding_issues_status: :no_safeguarding_issues_to_declare) }

    it 'displays the safeguarding declaration' do
      result = render_inline(component)

      expect(result.text).to include('Do you want to share any safeguarding issues?')
      expect(result.text).to include('No')
      expect(result.text).to include('Relevant information')
      expect(result.text).to include('Not entered')
    end
  end
end
