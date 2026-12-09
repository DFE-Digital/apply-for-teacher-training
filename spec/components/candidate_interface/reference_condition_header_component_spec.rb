require 'rails_helper'

RSpec.describe CandidateInterface::ReferenceConditionHeaderComponent, type: :component do
  let(:result) do
    render_inline(described_class.new(reference_condition:, provider_name: 'Uni'))
  end

  context 'when no reference condition' do
    let(:reference_condition) { nil }

    it 'renders default message' do
      expect(result).to have_text('If a person you’ve asked for a reference has not responded after 2 days, you can add a new one.')
      expect(result).to have_text('We’ll send reminder emails to them 7, 14 and 28 days after you asked them for a reference.')
      expect(result).to have_text('Find out more about who you should ask for a reference on the Get Into Teaching website (opens in new tab).')
    end
  end

  context 'when reference condition without description' do
    let(:reference_condition) { build(:reference_condition, description: nil) }

    it 'renders default message' do
      expect(result).to have_text('If a person you’ve asked for a reference has not responded after 2 days, you can add a new one.')
      expect(result).to have_text('We’ll send reminder emails to them 7, 14 and 28 days after you asked them for a reference.')
      expect(result).to have_text('Find out more about who you should ask for a reference on the Get Into Teaching website (opens in new tab).')
    end
  end

  context 'when reference condition with description' do
    subject(:content) { result.text.strip.split.join(' ') }

    let(:reference_condition) { build(:reference_condition, description: 'Provide many references') }

    it 'renders condition description' do
      expect(content).to have_text('Uni said: Provide many references')
      expect(content).to have_text('If a person you’ve asked for a reference has not responded after 2 days, you can add a new one.')
      expect(content).to have_text('We’ll send reminder emails to them 7, 14 and 28 days after you asked them for a reference.')
      expect(content).to have_text('Find out more about who you should ask for a reference on the Get Into Teaching website (opens in new tab).')
    end
  end

  context 'when reference condition is met' do
    let(:reference_condition) { build(:reference_condition, status: :met) }

    it 'renders condition description' do
      expect(result.text).to be_empty
    end
  end
end
