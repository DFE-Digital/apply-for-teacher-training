module EndOfCycle
  class SendWinterRejectByDefaultExplainerEmailToCandidatesWorker < ApplicationJob
    BATCH_SIZE = 120

    def perform
      return unless send_emails?

      BatchDelivery.new(relation:, batch_size: BATCH_SIZE).each do |batch_time, application_forms|
        SendWinterRejectByDefaultExplainerEmailToCandidatesBatchWorker
          .set(wait_until: batch_time)
          .perform_later(application_forms.pluck(:id))
      end
    end

    def relation
      ids = ApplicationChoice
              .rejected_by_default
              .where(current_recruitment_cycle_year: timetable.recruitment_cycle_year)
              .where('rejected_at >= ?', timetable.winter_reject_by_default_at)
              .pluck(:application_form_id).uniq
      ApplicationForm
        .joins(:candidate).merge(Candidate.for_transaction_emails)
        .where(id: ids)
        .distinct
    end

  private

    def send_emails?
      CandidateEmailTimetabler.new(timetable:).send_winter_reject_by_default_explainer?
    end

    def timetable
      @timetable ||= RecruitmentCycleTimetable.previous_timetable
    end
  end

  class SendWinterRejectByDefaultExplainerEmailToCandidatesBatchWorker < ApplicationJob
    def perform(application_form_ids)
      ApplicationForm.where(id: application_form_ids).includes(:application_choices).find_each do |application_form|
        if application_form.application_choices.pluck(:status).include?('offer')
          CandidateMailer.respond_to_offer_before_winter_deadline(application_form).deliver_later
        else
          CandidateMailer.winter_reject_by_default_explainer(application_form).deliver_later
        end
      end
    end
  end
end
