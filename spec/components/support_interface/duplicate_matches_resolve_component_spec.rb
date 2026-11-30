require 'rails_helper'

RSpec.describe SupportInterface::DuplicateMatchesResolveComponent do
  subject(:result) do
    render_inline(
      described_class.new(@duplicate_match1),
    )
  end

  let(:support_user) { create(:support_user, role: 'user_support') }

  before do
    # rubocop:disable-next RSpec/AnyInstance
    without_partial_double_verification do
      allow_any_instance_of(ActionView::Base).to receive(:current_support_user).and_return(support_user)
    end

    @duplicate_match1 = create(
      :duplicate_match,
      resolved:,
    )
  end

  context 'when duplicate match is resolved' do
    let(:resolved) { true }

    it 'shows button to unresolve duplicate match' do
      expect(result.css('.govuk-button').first.text).to eq('Mark as unresolved')
    end
  end

  context 'when duplicate match is not resolved' do
    let(:resolved) { false }

    it 'shows button to resolve duplicate match' do
      expect(result.css('.govuk-button').first.text).to eq('Mark as resolved')
    end
  end

  context 'when the support user has the technical_management role' do
    let(:support_user) { create(:support_user, role: 'technical_management') }
    let(:resolved) { false }

    it 'shows button to resolve duplicate match' do
      expect(result.css('.govuk-button').first.text).to eq('Mark as resolved')
    end
  end

  %w[service_administration research_and_design].each do |role|
    context "when the support user has the #{role} role" do
      let(:support_user) { create(:support_user, role:) }

      context 'when duplicate match is resolved' do
        let(:resolved) { true }

        it 'does not show the resolve button' do
          expect(result.css('.govuk-button')).to be_empty
          expect(result.text).not_to include('Mark as unresolved')
        end
      end

      context 'when duplicate match is not resolved' do
        let(:resolved) { false }

        it 'does not show the resolve button' do
          expect(result.css('.govuk-button')).to be_empty
          expect(result.text).not_to include('Mark as resolved')
        end
      end
    end
  end
end
