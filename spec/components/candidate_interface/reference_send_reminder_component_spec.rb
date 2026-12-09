require 'rails_helper'

RSpec.describe CandidateInterface::ReferenceSendReminderComponent, type: :component do
  let(:requested_at) { 3.days.ago }

  context 'when candidate can send a reminder to the referee' do
    context 'when the reminder was not sent' do
      it 'renders the button to send the reminder when the action type is button' do
        application_form = create(:application_form)
        reference = create(:reference, :feedback_requested, requested_at:, reminder_sent_at: nil, application_form:)
        result = render_inline(described_class.new(reference))
        expect(result.text).to include(t('application_form.references.send_reminder.post_offer_action'))
        expect(result.text).not_to include('You will be able')
      end

      it 'renders a link to send the reminder when action_type is link' do
        application_form = create(:application_form)
        reference = create(:reference, :feedback_requested, requested_at:, reminder_sent_at: nil, application_form:)
        result = render_inline(described_class.new(reference, action_type: :link))
        expect(result.css('a.govuk-link').text).to include('send a reminder')
        expect(result.text).to include("You can send a reminder to #{reference.name}.")
        expect(result.text).to include("We’ll also send one on #{(requested_at + 7.days).to_fs(:day_and_month)}.")
      end
    end

    context 'when a reminder was sent' do
      it 'renders the button to send the reminder when the action type is button' do
        application_form = create(:application_form)
        reference = create(:reference, :feedback_requested, requested_at:, reminder_sent_at: 49.hours.ago, application_form:)
        result = render_inline(described_class.new(reference))
        expect(result.text).to include(t('application_form.references.send_reminder.post_offer_action'))
        expect(result.text).not_to include('You will be able')
      end

      it 'renders the button to send the reminder when the action type is link' do
        application_form = create(:application_form)
        reference = create(:reference, :feedback_requested, requested_at:, reminder_sent_at: 49.hours.ago, application_form:)
        result = render_inline(described_class.new(reference, action_type: :link))
        expect(result.css('a.govuk-link').text).to include('send a reminder')
        expect(result.text).to include("You can send a reminder to #{reference.name}.")
        expect(result.text).to include("We’ll also send one on #{(requested_at + 7.days).to_fs(:day_and_month)}.")
      end
    end
  end

  context 'when the candidate can has requested a reference within the last 2 days' do
    let(:requested_at) { 1.day.ago }

    it 'renders a message explaining when candidate can send the reminder' do
      application_form = create(:application_form)
      reference = create(:reference, :feedback_requested, requested_at:, reminder_sent_at: nil, application_form:)
      result = render_inline(described_class.new(reference))
      expect(result.text).to include(
        I18n.t(
          'application_form.references.send_reminder.first_reminder',
          remind_again_at: (requested_at + 2.days).to_fs(:day_and_month),
          next_automated_reminder_at: (requested_at + 7.days).to_fs(:day_and_month),
        ),
      )
      expect(result.text).not_to include(t('application_form.references.send_reminder.post_offer_action'))
    end
  end

  context 'when the candidate can has sent a reminder within the last 2 days' do
    let(:reminder_sent_at) { 1.day.ago }

    it 'renders a message explaining when candidate can send the reminder' do
      application_form = create(:application_form)
      reference = create(:reference, :feedback_requested, requested_at:, reminder_sent_at:, application_form:)
      result = render_inline(described_class.new(reference))
      expect(result.text).to include(
        I18n.t(
          'application_form.references.send_reminder.remind_again',
          remind_again_at: (reminder_sent_at + 2.days).to_fs(:day_and_month),
          next_automated_reminder_at: (requested_at + 7.days).to_fs(:day_and_month),
        ),
      )
      expect(result.text).not_to include(t('application_form.references.send_reminder.post_offer_action'))
    end
  end

  describe '#next_automated_reminder_at' do
    context 'when the references was requested less than 7 days ago' do
      it 'returns the date of the first automated reminder' do
        application_form = create(:application_form)
        reference = create(:reference, :feedback_requested, application_form:)
        component = described_class.new(reference)
        expect(component.next_automated_reminder_at).to eq(reference.requested_at + 7.days)
      end
    end

    context 'when the references were requested less than 14 days ago' do
      it 'returns the date of the second automated reminder' do
        application_form = create(:application_form)
        reference = create(:reference, :feedback_requested, requested_at: 8.days.ago, application_form:)
        component = described_class.new(reference)
        expect(component.next_automated_reminder_at).to eq(reference.requested_at + 14.days)
      end
    end

    context 'when the references were requested less than 28 days ago' do
      it 'returns the date of the third automated reminder' do
        application_form = create(:application_form)
        reference = create(:reference, :feedback_requested, requested_at: 15.days.ago, application_form:)
        component = described_class.new(reference)
        expect(component.next_automated_reminder_at).to eq(reference.requested_at + 28.days)
      end
    end

    context 'when the references were requested more than 28 days ago' do
      it 'returns nil' do
        application_form = create(:application_form)
        reference = create(:reference, :feedback_requested, requested_at: 29.days.ago, application_form:)
        component = described_class.new(reference)
        expect(component.next_automated_reminder_at).to be_nil
      end
    end
  end

  describe '#remind_again_at' do
    context 'when a reminder has not been sent' do
      it 'returns a date 48 hours after the reference was requested' do
        application_form = create(:application_form)
        reference = create(:reference, :feedback_requested, application_form:)
        component = described_class.new(reference)
        expect(component.remind_again_at).to eq(reference.requested_at + 48.hours)
      end
    end

    context 'when a reminder has been sent' do
      it 'returns a date 48 hours after the reference the last reminder was sent' do
        application_form = create(:application_form)
        reference = create(:reference, :feedback_requested, reminder_sent_at: Time.zone.now, application_form:)
        component = described_class.new(reference)
        expect(component.remind_again_at).to eq(reference.reminder_sent_at + 48.hours)
      end
    end
  end
end
