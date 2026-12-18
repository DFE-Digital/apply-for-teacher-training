module EndOfCycle
  class SendWinterDeclineByDefaultExplainerEmailToCandidatesWorker < ApplicationJob
    BATCH_SIZE = 120

    def perform
      return unless send_emails?

      BatchDelivery.new(relation:, batch_size: BATCH_SIZE).each do |batch_time, application_forms|
        SendWinterDeclineByDefaultExplainerEmailToCandidatesBatchWorker.set(wait_until: batch_time).perform_later(application_forms.pluck(:id))
      end
    end

    def relation
      ids = ApplicationChoice.declined_by_default
                             .where(current_recruitment_cycle_year: timetable.recruitment_cycle_year)
                             .where('declined_at >= ?', timetable.winter_decline_by_default_at)
                             .pluck(:application_form_id).uniq
      ApplicationForm
        .joins(:candidate).merge(Candidate.for_transaction_emails)
        .where(id: ids)
        .distinct
    end

  private

    def send_emails?
      CandidateEmailTimetabler.new(timetable:).send_winter_decline_by_default_explainer?
    end

    def timetable
      @timetable ||= RecruitmentCycleTimetable.previous_timetable
    end
  end

  class SendWinterDeclineByDefaultExplainerEmailToCandidatesBatchWorker < ApplicationJob
    def perform(application_form_ids)
      ApplicationForm.where(id: application_form_ids).includes(:application_choices).find_each do |application_form|
        CandidateMailer.winter_decline_by_default_explainer(application_form).deliver_later
      end
    end
  end
end
