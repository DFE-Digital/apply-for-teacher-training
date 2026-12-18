require 'rails_helper'

RSpec.describe EndOfCycle::SendWinterRejectByDefaultReminderToProvidersWorker do
  let(:instance) { described_class.new }
  let(:previous_year) { RecruitmentCycleTimetable.previous_year }

  describe '#perform' do
    context 'is before or after the date for sending the reminder' do
      it 'does not enqueue the batch worker' do
        travel_temporarily_to(email_send_date - 1.day) do
          application_choice = create(
            :application_choice,
            :awaiting_provider_decision,
            current_recruitment_cycle_year: previous_year,
            application_form: create(:application_form, recruitment_cycle_year: previous_year),
          )
          create(:provider_permissions, provider: application_choice.provider)

          expect { described_class.new.perform }.not_to enqueue_job(EndOfCycle::SendWinterRejectByDefaultReminderToProvidersBatchWorker)
        end
      end
    end

    context 'when winter reject by default is set, and it is on the reminder date' do
      it 'calls batch worker with application choices with start dates after september' do
        travel_temporarily_to(email_send_date) do
          allow(instance).to receive(:send_email?).and_return(true)

          _rejected_by_default_choice = create(:application_choice, :rejected_by_default, current_recruitment_cycle_year: previous_year)
          _declined_by_default_choice = create(:application_choice, :declined_by_default, current_recruitment_cycle_year: previous_year)
          interviewing_choice = create(:application_choice, :interviewing, current_recruitment_cycle_year: previous_year)
          awaiting_decision_choice = create(:application_choice, :awaiting_provider_decision, current_recruitment_cycle_year: previous_year)
          inactive_choice = create(:application_choice, :inactive, current_recruitment_cycle_year: previous_year)
          _this_cycle_choice = create(:application_choice, :awaiting_provider_decision, current_recruitment_cycle_year: RecruitmentCycleTimetable.current_year)

          # These two application choices should not be included
          create(:application_choice, :rejected, current_recruitment_cycle_year: previous_year)
          create(:application_choice, :unsubmitted, current_recruitment_cycle_year: previous_year)

          expect { instance.perform }.to enqueue_job(EndOfCycle::SendWinterRejectByDefaultReminderToProvidersBatchWorker).with(
            contain_exactly(
              interviewing_choice.provider.id, awaiting_decision_choice.provider.id, inactive_choice.provider.id,
            ),
          )
        end
      end
    end
  end

  def email_send_date
    EndOfCycle::ProviderEmailTimetabler.new.reject_by_default_reminder_provider_date
  end
end
