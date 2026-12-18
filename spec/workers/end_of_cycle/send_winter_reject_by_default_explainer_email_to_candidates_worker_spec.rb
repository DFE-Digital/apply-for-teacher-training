require 'rails_helper'

RSpec.describe EndOfCycle::SendWinterRejectByDefaultExplainerEmailToCandidatesWorker do
  let(:previous_timetable) { RecruitmentCycleTimetable.previous_timetable }
  let(:previous_year) { RecruitmentCycleTimetable.previous_year }
  let(:winter_reject_by_default_date) { previous_timetable.winter_reject_by_default_at }
  let(:reject_by_default_date) { previous_timetable.reject_by_default_at }
  let(:instance) { described_class.new }

  describe '#perform' do
    context 'before or after the date for sending the winter explainer email' do
      before do
        allow(instance).to receive(:send_emails?).and_return(false)
      end

      it 'does not enqueue the batch worker' do
        create(
          :application_choice,
          :rejected_by_default,
          rejected_at: winter_reject_by_default_date + 1.hour,
          current_recruitment_cycle_year: previous_year,
          application_form: create(:application_form, recruitment_cycle_year: previous_year),
        )
        allow(EndOfCycle::SendWinterRejectByDefaultExplainerEmailToCandidatesBatchWorker).to receive(:set)
        described_class.perform_now
        expect(EndOfCycle::SendWinterRejectByDefaultExplainerEmailToCandidatesBatchWorker).not_to have_received(:set)
      end
    end

    context 'the date for sending the explainer email' do
      let(:instance) { described_class.new }

      before do
        allow(instance).to receive(:send_emails?).and_return(true)
      end

      it 'enqueues batch worker' do
        rejected_with_offer = create(:application_form, recruitment_cycle_year: previous_year)
        create(
          :application_choice,
          :rejected_by_default,
          rejected_at: winter_reject_by_default_date + 1.hour,
          application_form: rejected_with_offer,
          current_recruitment_cycle_year: previous_year,
        )
        create(
          :application_choice,
          :offered,
          rejected_at: winter_reject_by_default_date + 1.hour,
          application_form: rejected_with_offer,
          current_recruitment_cycle_year: previous_year,
        )

        rejected_without_offer = create(:application_form, recruitment_cycle_year: previous_year)
        create(
          :application_choice,
          :rejected_by_default,
          rejected_at: winter_reject_by_default_date + 1.hour,
          application_form: rejected_without_offer,
          current_recruitment_cycle_year: previous_year,
        )

        last_september_form = create(:application_form, recruitment_cycle_year: previous_year)
        create(
          :application_choice,
          :rejected_by_default,
          rejected_at: reject_by_default_date + 1.hour,
          application_form: last_september_form,
          current_recruitment_cycle_year: previous_year,
        )
        duplication_january_course_form = create(:application_form)
        create(
          :application_choice,
          :rejected_by_default,
          application_form: duplication_january_course_form,
        )

        # These applications should not be included
        create(:application_choice, :inactive, application_form: build(:application_form, recruitment_cycle_year: previous_year))
        create(:application_choice, :interviewing, application_form: build(:application_form, recruitment_cycle_year: previous_year))
        create(:application_choice, :awaiting_provider_decision, application_form: build(:application_form, recruitment_cycle_year: previous_year))

        worker = instance_double(ActiveJob::ConfiguredJob)
        allow(EndOfCycle::SendWinterRejectByDefaultExplainerEmailToCandidatesBatchWorker).to receive(:set).and_return(worker)
        allow(worker).to receive(:perform_later)

        instance.perform

        expect(EndOfCycle::SendWinterRejectByDefaultExplainerEmailToCandidatesBatchWorker).to have_received(:set)
        expect(worker).to have_received(:perform_later).with([rejected_with_offer.id, rejected_without_offer.id])
      end
    end
  end
end
