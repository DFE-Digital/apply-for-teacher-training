require 'rails_helper'

RSpec.describe 'Add another previous teacher training' do
  include DfESignInHelpers
  include DfE::Bigquery::TestHelper

  before do
    stub_bigquery_non_disclosure_trainee_withdrawals_request
  end

  scenario 'Support user adds another previous teacher training' do
    given_i_am_a_support_user
    and_an_application_exists
    and_a_provider_exists
    and_i_visit_the_support_page
    when_click_on_the_candidate
    then_can_see_the_previous_teacher_training_section

    when_i_click_on_add_another_course
    then_i_see_the_previous_teacher_training_details_form

    when_i_click_save_and_continue
    then_i_see_validation_errors_for_each_field

    when_i_fill_in_the_previous_teacher_training_details_form
    and_i_click_save_and_continue
    then_i_can_see_the_previous_teacher_training_has_been_updated
    and_i_can_see_the_new_previous_teacher_training_has_been_added
  end

private

  def given_i_am_a_support_user
    sign_in_as_support_user
  end

  def and_a_provider_exists
    @provider = create(:provider, name: 'University of Oxford')
  end

  def and_an_application_exists
    @application_form = create(:completed_application_form)
    @previous_teacher_training = @application_form.previous_teacher_trainings.last
  end

  def and_i_visit_the_support_page
    visit support_interface_path
  end

  def when_click_on_the_candidate
    click_on @application_form.full_name
  end

  def then_can_see_the_previous_teacher_training_section
    within('#safeguarding-section') do
      expect(page).to have_text('Previous teacher training')
      expect(page).to have_element(
        :dt,
        text: 'Have you started an initial teacher training (ITT) course in England that you did not finish or pass?',
        class: 'govuk-summary-list__key',
      )
      expect(page).to have_element(
        :dd,
        text: 'Yes',
        class: 'govuk-summary-list__value',
      )
      expect(page).to have_element(
        :dd,
        text: 'Change whether you started a teacher training course in England that you did not finish or pass',
        class: 'govuk-summary-list__actions',
      )
      expect(page).to have_css("#previous-teacher-training-#{@previous_teacher_training.id}")
      expect(page).to have_element(
        :dt,
        text: 'Training provider',
        class: 'govuk-summary-list__key',
      )
      expect(page).to have_element(
        :dd,
        text: @previous_teacher_training.provider_name,
        class: 'govuk-summary-list__value',
      )
      expect(page).to have_element(
        :dt,
        text: 'Course dates',
        class: 'govuk-summary-list__key',
      )
      expect(page).to have_element(
        :dd,
        text: "From #{@previous_teacher_training.started_at.to_fs(:month_and_year)} to #{@previous_teacher_training.ended_at.to_fs(:month_and_year)}",
        class: 'govuk-summary-list__value',
      )
      expect(page).to have_element(
        :dt,
        text: 'Details',
        class: 'govuk-summary-list__key',
      )
      expect(page).to have_element(
        :dd,
        text: @previous_teacher_training.details,
        class: 'govuk-summary-list__value',
      )
    end
  end

  def when_i_click_on_add_another_course
    click_on 'Add another course'
  end

  def then_i_can_see_the_edit_previous_teacher_training_form
    expect(page).to have_current_path(
      support_interface_application_form_edit_declaration_previous_teacher_trainings_path(
        @application_form,
        @application_form.published_previous_teacher_trainings.last,
      ),
    )
    expect(page).to have_element(:h1, text: 'Edit previous teacher training')
    expect(page).to have_element(
      :legend,
      text: 'Has the candidate started an initial teacher training (ITT) course in England that they did not finish or pass?',
    )
    expect(page).to have_field('Yes', checked: true, type: :radio)
    expect(page).to have_field('No', checked: false, type: :radio)
    expect(page).to have_field('Zendesk ticket', type: :text)
    expect(page).to have_button('Save and continue')
  end

  def when_i_select_no
    choose 'No'
  end

  def and_i_fill_in_a_zendesk_ticket
    fill_in 'Zendesk ticket', with: 'https://becomingateacher.zendesk.com/agent/tickets/12345'
  end

  def and_i_click_save_and_continue
    click_on 'Save and continue'
  end
  alias_method :when_i_click_save_and_continue, :and_i_click_save_and_continue

  def then_i_can_see_the_previous_teacher_training_has_been_updated
    expect(page).to have_text('Previous teacher training updated')
  end

  def and_i_can_see_the_new_previous_teacher_training_has_been_added
    then_can_see_the_previous_teacher_training_section
    within('#safeguarding-section') do
      expect(page).to have_element(
        :dt,
        text: 'Training provider',
        class: 'govuk-summary-list__key',
      )
      expect(page).to have_element(
        :dd,
        text: 'University of Oxford',
        class: 'govuk-summary-list__value',
      )
      expect(page).to have_element(
        :dt,
        text: 'Course dates',
        class: 'govuk-summary-list__key',
      )
      expect(page).to have_element(
        :dd,
        text: 'From September 2022 to December 2022',
        class: 'govuk-summary-list__value',
      )
      expect(page).to have_element(
        :dt,
        text: 'Details',
        class: 'govuk-summary-list__key',
      )
      expect(page).to have_element(
        :dd,
        text: 'Some details about the previous teacher training',
        class: 'govuk-summary-list__value',
      )
    end
  end

  def then_i_see_the_previous_teacher_training_details_form
    expect(page).to have_current_path(
      support_interface_application_form_new_teacher_training_previous_teacher_trainings_path(
        @application_form,
      ),
    )
    expect(page).to have_element(:h1, text: 'Add previous teacher training')
    expect(page).to have_field('Name of the training provider')
    # Start date
    expect(page).to have_field('support_interface_application_forms_previous_teacher_trainings_teacher_training_form_started_at_2i')
    expect(page).to have_field('support_interface_application_forms_previous_teacher_trainings_teacher_training_form_started_at_1i')
    # End date
    expect(page).to have_field('support_interface_application_forms_previous_teacher_trainings_teacher_training_form_ended_at_2i')
    expect(page).to have_field('support_interface_application_forms_previous_teacher_trainings_teacher_training_form_ended_at_1i')
    expect(page).to have_field('Zendesk ticket', type: :text)
    expect(page).to have_button('Save and continue')
  end

  def when_i_fill_in_the_previous_teacher_training_details_form
    select @provider.name, from: 'Name of the training provider'
    fill_in 'support-interface-application-forms-previous-teacher-trainings-teacher-training-form-started-at-field-error', with: '09'
    fill_in 'support_interface_application_forms_previous_teacher_trainings_teacher_training_form_started_at_1i', with: '2022'
    fill_in 'support-interface-application-forms-previous-teacher-trainings-teacher-training-form-ended-at-field-error', with: '12'
    fill_in 'support_interface_application_forms_previous_teacher_trainings_teacher_training_form_ended_at_1i', with: '2022'
    fill_in 'Details', with: 'Some details about the previous teacher training'
    fill_in 'Zendesk ticket', with: 'https://becomingateacher.zendesk.com/agent/tickets/12345'
  end

  def then_i_see_validation_errors_for_each_field
    expect(page).to have_text('There is a problem')

    expect(page).to have_text('Enter the name of the training provider')
    expect(page).to have_text('Enter the date that the candidate started the training course')
    expect(page).to have_text('Enter the date that the candidate left the training course')
    expect(page).to have_text('Enter details about the previous teacher training courses')
    expect(page).to have_text('Enter a Zendesk ticket URL')
  end
end
