require 'rails_helper'

RSpec.describe 'Post-offer references', :with_audited do
  include CandidateHelper
  include ActiveSupport::Testing::TimeHelpers

  scenario 'Candidate sends a reminder email to a reference', time: mid_cycle do
    given_i_am_signed_in_with_one_login
    and_i_have_an_accepted_offer_from_previous_cycle

    when_i_visit_the_application_dashboard
    then_i_see_the_post_offer_dashboard
    and_i_see_my_recently_requested_references

    travel_to(2.days.from_now) do
      when_i_visit_the_application_dashboard
      then_i_can_send_a_reminder_to_my_requested_references

      when_i_click_to_send_a_reminder_to_my_first_requested_reference
      then_i_see_the_send_reminder_page

      when_i_click_on_send_a_reminder
      then_i_can_see_that_a_reminder_was_sent
      and_i_can_not_send_another_reminder_to_my_first_requested_references
    end

    travel_to(@reference1.reminder_sent_at + 2.days + 1.hour) do
      when_i_visit_the_application_dashboard
      then_i_can_send_a_reminder_to_my_requested_first_reference
    end
  end

  private

  def and_i_have_an_accepted_offer_from_previous_cycle
    @application_form = create(:completed_application_form, candidate: @current_candidate, references_count: 0)
    @reference1 = create(:reference, :feedback_requested, application_form: @application_form)
    @reference2 = create(:reference, :feedback_requested, application_form: @application_form)

    @application_choice = create(
      :application_choice,
      :accepted,
      application_form: @application_form,
    )
  end

  def when_i_visit_the_application_dashboard
    visit candidate_interface_application_choices_path
  end

  def then_i_see_the_post_offer_dashboard
    expect(page).to have_text("Your offer for #{@application_choice.current_course.name_and_code}")
    expect(page).to have_text("You have accepted an offer from #{@application_choice.course_option.course.provider.name} to study #{@application_choice.course.name_and_code}.")
    expect(page).to have_text('References')
    expect(page).to have_text('Offer conditions')
    expect(page).to have_text("#{@application_choice.offer.conditions.first.text} Pending", normalize_ws: true)
  end

  def and_i_see_my_recently_requested_references
    [@reference1, @reference2].each do |reference|
      within("#reference-#{reference.id}") do
        expect(page).to have_text(reference.name)
        expect(page).to have_element(:strong, text: 'Requested', class: 'govuk-tag')
        expect(page).to have_text("Request sent on #{reference.requested_at.to_fs(:govuk_date)}")
        expect(page).to have_link("cancel request for #{reference.name}")
        reminder_date = reference.requested_at + 2.days
        auto_reminder_date = reference.requested_at + 7.days
        expect(page).to have_text(
          "You can send a reminder from #{reminder_date.to_fs(:day_and_month)}. We’ll also send one on #{auto_reminder_date.to_fs(:day_and_month)}.",
        )
      end
    end
  end

  def then_i_can_send_a_reminder_to_my_requested_references
    [@reference1, @reference2].each do |reference|
      within("#reference-#{reference.id}") do
        expect(page).to have_text(reference.name)
        expect(page).to have_text("Request sent on #{reference.requested_at.to_fs(:govuk_date)}")
        expect(page).to have_link("send a reminder to #{reference.name}")
        auto_reminder_date = reference.requested_at + 7.days
        expect(page).to have_text(
          "You can send a reminder to #{reference.name}. We’ll also send one on #{auto_reminder_date.to_fs(:day_and_month)}.",
        )
      end
    end
  end

  def when_i_click_to_send_a_reminder_to_my_first_requested_reference
    click_on "send a reminder to #{@reference1.name}"
  end

  def then_i_can_see_that_a_reminder_was_sent
    within(".govuk-notification-banner--success") do
      expect(page).to have_text("Reminder sent to #{@reference1.name}")
    end
  end

  def then_i_see_the_send_reminder_page
    expect(page).to have_current_path(candidate_interface_references_new_reminder_path(@reference1.id))
    expect(page).to have_text("Would you like to send a reminder to #{@reference1.name}")
    auto_reminder_date = @reference1.requested_at + 7.days
    expect(page).to have_text("They’ll also get an automatic reminder on #{auto_reminder_date.to_fs(:govuk_date)}.")
  end

  def when_i_click_on_send_a_reminder
    click_on 'Send a reminder'
  end

  def and_i_can_not_send_another_reminder_to_my_first_requested_references
    @reference1.reload
    within("#reference-#{@reference1.id}") do
      expect(page).to have_text("Reminder sent on #{@reference1.reminder_sent_at.to_fs(:govuk_date)}")
      next_reminder_date = @reference1.reminder_sent_at + 2.days
      auto_reminder_date = @reference1.requested_at + 7.days
      expect(page).to have_text(
        "You can send another reminder from #{next_reminder_date.to_fs(:day_and_month)}. We’ll also send one on #{auto_reminder_date.to_fs(:day_and_month)}.",
      )
    end
  end

  def then_i_can_send_a_reminder_to_my_requested_first_reference
    within("#reference-#{@reference1.id}") do
      expect(page).to have_text(@reference1.name)
      expect(page).to have_text("Reminder sent on #{@reference1.reminder_sent_at.to_fs(:govuk_date)}")
      expect(page).to have_link("send a reminder to #{@reference1.name}")
      auto_reminder_date = @reference1.requested_at + 7.days
      expect(page).to have_text(
        "You can send a reminder to #{@reference1.name}. We’ll also send one on #{auto_reminder_date.to_fs(:day_and_month)}.",
      )
    end
  end
end
