class Candidate::EndOfCyclePreview < ActionMailer::Preview
  include PreviewProviderHelper

  def eoc_first_deadline_reminder
    application_form = FactoryBot.build(
      :application_form,
      first_name: 'Tester',
    )

    CandidateMailer.eoc_first_deadline_reminder(application_form)
  end

  def end_of_cycle_reminder_with_secondary_applications
    course = FactoryBot.create(
      :course,
      :with_course_options,
      :secondary,
      provider:,
    )
    application_choice = FactoryBot.create(:application_choice, course:)

    CandidateMailer.eoc_first_deadline_reminder(application_choice.application_form)
  end

  def new_cycle_has_started
    application_form = FactoryBot.build(:completed_application_form, first_name: 'Tester')

    CandidateMailer.new_cycle_has_started(application_form)
  end

  def find_has_opened
    application_form = FactoryBot.build(:application_form, first_name: 'Tester', submitted_at: nil)

    CandidateMailer.find_has_opened(application_form)
  end

  def find_has_opened_no_name
    application_form = FactoryBot.build(:application_form, first_name: nil, submitted_at: nil)

    CandidateMailer.find_has_opened(application_form)
  end

  def eoc_second_deadline_reminder
    application_form = FactoryBot.build(
      :application_form,
      first_name: 'Tester',
    )

    CandidateMailer.eoc_second_deadline_reminder(application_form)
  end

  def eoc_first_deadline_reminder_with_no_first_name
    application_form = FactoryBot.build(
      :application_form,
      first_name: nil,
    )

    CandidateMailer.eoc_first_deadline_reminder(application_form)
  end

  def eoc_second_deadline_reminder_with_no_first_name
    application_form = FactoryBot.build(
      :application_form,
      first_name: nil,
    )

    CandidateMailer.eoc_second_deadline_reminder(application_form)
  end

  def application_deadline_has_passed
    application_form = FactoryBot.build(
      :application_form,
      first_name: 'Rocket',
    )

    CandidateMailer.application_deadline_has_passed(application_form)
  end

  def respond_to_offer_before_deadline_one_application_choice
    application_form = FactoryBot.build(:application_form, :submitted, first_name: 'Bart')
    course = FactoryBot.build(:course, provider:)
    course_option = FactoryBot.build(:course_option, course:)
    FactoryBot.create(:application_choice, :offer, application_form:, course_option:)

    CandidateMailer.respond_to_offer_before_deadline(application_form)
  end

  def respond_to_offer_before_deadline_many_application_choices
    application_form = FactoryBot.build(:application_form, :submitted, first_name: 'Bart')
    course_1 = FactoryBot.build(:course, provider:)
    course_option_1 = FactoryBot.build(:course_option, course: course_1)
    FactoryBot.create(:application_choice, :offer, application_form:, course_option: course_option_1)

    course_2 = FactoryBot.build(:course, provider:)
    course_option_2 = FactoryBot.build(:course_option, course: course_2)
    FactoryBot.create(:application_choice, :offer, application_form:, course_option: course_option_2)

    CandidateMailer.respond_to_offer_before_deadline(application_form)
  end

  def reject_by_default_explainer_one_application_choice
    application_form = FactoryBot.build(:application_form, first_name: 'Lisa')
    course = FactoryBot.build(:course, provider:)
    course_option = FactoryBot.build(:course_option, course:)
    FactoryBot.create(:application_choice, :rejected_by_default, application_form:, course_option:)

    CandidateMailer.reject_by_default_explainer(application_form)
  end

  def reject_by_default_explainer_many_application_choices
    application_form = FactoryBot.build(:application_form, first_name: 'Lisa')

    course_1 = FactoryBot.build(:course, provider:)
    course_option_1 = FactoryBot.build(:course_option, course: course_1)
    FactoryBot.create(:application_choice, :rejected_by_default, application_form:, course_option: course_option_1)

    course_2 = FactoryBot.build(:course, provider:)
    course_option_2 = FactoryBot.build(:course_option, course: course_2)
    FactoryBot.create(:application_choice, :rejected_by_default, application_form:, course_option: course_option_2)

    CandidateMailer.reject_by_default_explainer(application_form)
  end

  def visa_sponsorship_deadline_reminder
    course = FactoryBot.build_stubbed(
      :course,
      :with_course_options,
      :primary,
      provider:,
      can_sponsor_skilled_worker_visa: true,
      can_sponsor_student_visa: true,
      visa_sponsorship_application_deadline_at: 1.month.from_now,
    )

    application_form = FactoryBot.build_stubbed(
      :application_form,
      :minimum_info,
      first_name: 'Fred',
    )
    CandidateMailer.visa_sponsorship_deadline_reminder(application_form, course)
  end

  def visa_sponsorship_deadline_reminder_for_secondary_course
    course = FactoryBot.build_stubbed(
      :course,
      :with_course_options,
      :secondary,
      provider:,
      can_sponsor_skilled_worker_visa: true,
      can_sponsor_student_visa: true,
      visa_sponsorship_application_deadline_at: 1.month.from_now,
    )

    application_form = FactoryBot.build_stubbed(
      :application_form,
      :minimum_info,
      first_name: 'Fred',
    )

    CandidateMailer.visa_sponsorship_deadline_reminder(application_form, course)
  end

  def visa_sponsorship_deadline_change
    course = FactoryBot.build_stubbed(
      :course,
      :primary,
      provider:,
      can_sponsor_skilled_worker_visa: true,
      can_sponsor_student_visa: true,
      visa_sponsorship_application_deadline_at: 1.month.from_now,
    )
    application_form = FactoryBot.build_stubbed(
      :application_form,
      :minimum_info,
      first_name: 'Fred',
    )

    CandidateMailer.visa_sponsorship_deadline_change(application_form, course)
  end

  def visa_sponsorship_deadline_change_for_secondary_course
    course = FactoryBot.build_stubbed(
      :course,
      :secondary,
      provider:,
      can_sponsor_skilled_worker_visa: true,
      can_sponsor_student_visa: true,
      visa_sponsorship_application_deadline_at: 1.month.from_now,
    )
    application_form = FactoryBot.build_stubbed(
      :application_form,
      :minimum_info,
      first_name: 'Fred',
    )

    CandidateMailer.visa_sponsorship_deadline_change(application_form, course)
  end

  def winter_reject_by_default_explainer_one_application_choice
    application_form = FactoryBot.build(:application_form, first_name: 'Lisa')
    course = FactoryBot.build(:course, start_date: "01/01/#{RecruitmentCycleTimetable.current_year + 1}", provider:)
    course_option = FactoryBot.build(:course_option, course:)
    FactoryBot.create(:application_choice, :rejected_by_default, application_form:, course_option:)

    CandidateMailer.winter_reject_by_default_explainer(application_form)
  end

  def winter_reject_by_default_explainer_many_application_choices
    application_form = FactoryBot.build(:application_form, first_name: 'Lisa')
    course = FactoryBot.build(:course, start_date: "01/01/#{RecruitmentCycleTimetable.current_year + 1}", provider:)
    course_option = FactoryBot.build(:course_option, course:)
    FactoryBot.create_list(:application_choice, 2, :rejected_by_default, application_form:, course_option:)

    CandidateMailer.winter_reject_by_default_explainer(application_form)
  end

  def respond_to_offer_before_winter_deadline_one_application_choice
    application_form = FactoryBot.build(:application_form, :submitted, first_name: 'Bart')
    course = FactoryBot.build(:course, start_date: "01/01/#{RecruitmentCycleTimetable.current_year + 1}", provider:)
    course_option = FactoryBot.build(:course_option, course:)
    FactoryBot.create(:application_choice, :offer, application_form:, course_option:)

    CandidateMailer.respond_to_offer_before_winter_deadline(application_form)
  end

  def respond_to_offer_before_winter_deadline_many_application_choices
    application_form = FactoryBot.build(:application_form, :submitted, first_name: 'Bart')
    course_1 = FactoryBot.build(:course, start_date: "01/01/#{RecruitmentCycleTimetable.current_year + 1}", provider:)
    course_option_1 = FactoryBot.build(:course_option, course: course_1)
    FactoryBot.create(:application_choice, :offer, application_form:, course_option: course_option_1)
    course_2 = FactoryBot.build(:course, start_date: "01/01/#{RecruitmentCycleTimetable.current_year + 1}", provider:)
    course_option_2 = FactoryBot.build(:course_option, course: course_2)
    FactoryBot.create(:application_choice, :offer, application_form:, course_option: course_option_2)

    CandidateMailer.respond_to_offer_before_winter_deadline(application_form)
  end

  def decline_by_default_explainer_one_application_choice
    application_form = FactoryBot.build(:application_form, :submitted, first_name: 'Lisa')
    course = FactoryBot.build(:course, provider:)
    course_option = FactoryBot.build(:course_option, course:)
    FactoryBot.create(:application_choice, :declined_by_default, application_form:, course_option:)

    CandidateMailer.decline_by_default_explainer(application_form)
  end

  def decline_by_default_explainer_many_application_choices
    application_form = FactoryBot.build(:application_form, :submitted, first_name: 'Lisa')
    course = FactoryBot.build(:course, provider:)
    course_option = FactoryBot.build(:course_option, course:)
    FactoryBot.create_list(:application_choice, 2, :declined_by_default, application_form:, course_option:)

    CandidateMailer.decline_by_default_explainer(application_form)
  end

  def winter_decline_by_default_explainer_one_application_choice
    application_form = FactoryBot.build(:application_form, :submitted, first_name: 'Lisa')
    course = FactoryBot.build(:course, start_date: "01/01/#{RecruitmentCycleTimetable.current_year + 1}", provider:)
    course_option = FactoryBot.build(:course_option, course:)
    FactoryBot.create(:application_choice, :declined_by_default, application_form:, course_option:)

    CandidateMailer.winter_decline_by_default_explainer(application_form)
  end

  def winter_decline_by_default_explainer_many_application_choices
    application_form = FactoryBot.build(:application_form, :submitted, first_name: 'Lisa')
    course = FactoryBot.build(:course, start_date: "01/01/#{RecruitmentCycleTimetable.current_year + 1}", provider:)
    course_option = FactoryBot.build(:course_option, course:)
    FactoryBot.create_list(:application_choice, 2, :declined_by_default, application_form:, course_option:)

    CandidateMailer.winter_decline_by_default_explainer(application_form)
  end

private

  def provider
    @provider ||= FactoryBot.build(:provider, code: unique_provider_code)
  end
end
