require 'rails_helper'

RSpec.describe 'Unlocking non editable sections temporarily via support' do
  include DfESignInHelpers
  include CandidateHelper

  scenario 'Unlocking some sections via support', :with_audited do
    given_i_am_a_support_user
    and_there_is_a_submitted_application
    when_i_visit_the_application_page
    and_i_click_to_change_the_editable_sections
    then_i_do_not_see_references_or_safeguarding
    and_i_click_update
    then_i_see_a_validation_message

    when_i_check_degrees
    and_i_check_english_gcse
    and_i_add_an_audit_comment
    and_i_check_to_say_i_have_spoken_to_the_policy_team
    and_click_update
    then_i_see_the_application_page
    and_the_application_is_now_updated_with_the_temporarily_editable_sections

    when_i_signout
    when_candidate_with_submitted_application_logged_in
    then_candidate_can_edit_degrees
    and_candidate_can_edit_english_gcse

    when_the_editable_time_is_expired
    then_candidate_can_not_edit_degrees
    and_candidate_can_not_delete_degrees
    and_candidate_can_not_edit_english_gcse
  end

  def given_i_am_a_support_user
    sign_in_as_support_user
  end

  def and_there_is_a_submitted_application
    @application_form = create(
      :application_form,
      :completed,
      :with_degree_and_gcses,
      application_choices_count: 3,
      submitted_at: 10.days.ago,
    )
    @application_form.application_qualifications.degrees.first.update!(predicted_grade: false)
    @degree = create(
      :application_qualification,
      application_form: @application_form,
      level: 'degree',
      qualification_type: 'Bachelor of Science',
      subject: 'Rocket',
      grade: 'First-class honours',
      predicted_grade: false,
      award_year: '2020',
      institution_name: 'School of Awesomeness',
    )
    create(:application_choice, :awaiting_provider_decision, application_form: @application_form)
  end

  def when_i_visit_the_application_page
    visit support_interface_application_form_path(@application_form.id)
  end

  def and_i_click_to_change_the_editable_sections
    within_summary_row 'Is this application editable' do
      click_link_or_button 'Change'
    end
  end

  def then_i_do_not_see_references_or_safeguarding
    expect(page).to have_no_text 'References'
    expect(page).to have_no_text 'Safeguarding issues'
  end

  def and_i_click_update
    click_link_or_button 'Update'
  end

  def then_i_see_a_validation_message
    within('.govuk-error-summary__list') do
      expect(page).to have_text('Add a link to the Zendesk ticket')
      expect(page).to have_text('Select if you have received Policy confirmation')
    end
  end

  def when_i_check_degrees
    check 'Degree'
  end

  def and_i_check_english_gcse
    check 'English GCSE or equivalent'
  end

  def and_i_add_an_audit_comment
    fill_in 'Zendesk ticket', with: 'https://becomingateacher.zendesk.com/agent/tickets/12345'
  end

  def and_i_check_to_say_i_have_spoken_to_the_policy_team
    check 'I have spoken to and received confirmation from the Policy team to action this request.'
  end

  def and_click_update
    click_link_or_button 'Update'
  end

  def then_i_see_the_application_page
    expect(page).to have_text('Candidate can now edit relevant sections of their application')
    expect(page).to have_current_path(support_interface_application_form_path(@application_form.id))
  end

  def and_the_application_is_now_updated_with_the_temporarily_editable_sections
    @application_form.reload
    expect(@application_form.editable_sections).to contain_exactly('english_gcse', 'degrees')
    expect(@application_form.editable_until.to_f).to be_within(0.1).of(
      Rails.configuration.x.sections.editable_window_days.days.from_now.end_of_day.to_f,
    )
  end

  def when_i_signout
    click_link_or_button 'Sign out'
  end

  def when_candidate_with_submitted_application_logged_in
    expect(@application_form.submitted_applications?).to be true
    login_as(@application_form.candidate)
    visit root_path
  end

  def then_candidate_can_edit_degrees
    click_link_or_button 'Your details'
    click_link_or_button 'Degree'

    expect(page).to have_text('Change country for Bachelor of Science, Rocket, School of Awesomeness, 2020')
    click_link_or_button 'Change country for Bachelor of Science, Rocket, School of Awesomeness, 2020'
    choose 'Another country'
    select 'Brazil', from: 'Country or territory'
    and_i_click_save_and_continue
    expect(page).to have_current_path(candidate_interface_degree_type_path)
  end

  def and_candidate_can_edit_english_gcse
    click_link_or_button 'Your details'
    click_link_or_button 'English GCSE or equivalent'
    expect(page).to have_text('Change qualification for GCSE, english')
    click_link_or_button 'Change qualification for GCSE, english'
    choose 'UK O level (from before 1989)'
    and_i_click_save_and_continue
    fill_in 'Grade', with: 'BB'
    and_i_click_save_and_continue
    fill_in 'What year was your English UK O level (from before 1989) awarded?', with: '1988'
    and_i_click_save_and_continue
    expect(page).to have_current_path(candidate_interface_gcse_review_path('english'))
    expect(page).to have_text('UK O level (from before 1989)')
    expect(page).to have_text('BB')
    expect(page).to have_text('1988')
    expect(page).to have_text('Change qualification for UK O level (from before 1989), english')

    click_link_or_button 'Change qualification for UK O level (from before 1989), english'
    choose 'GCSE'
    and_i_click_save_and_continue

    expect(page).to have_text('English (Single award)')
    check 'English (Single award)'
    fill_in 'candidate_interface_english_gcse_grade_form[grade_english_single]', with: 'C'
    and_i_click_save_and_continue
    fill_in 'What year was your English GCSE awarded?', with: '2022'
    and_i_click_save_and_continue

    expect(page).to have_text('Change qualification for GCSE, english')
    expect(page).to have_text('Grade')
    expect(page).to have_text('C (English Single award)')
    expect(page).to have_text('Year awarded 2022')
  end

  def when_the_editable_time_is_expired
    logout
    advance_time_to(6.days.from_now)
    when_candidate_with_submitted_application_logged_in
  end

  def then_candidate_can_not_edit_degrees
    click_link_or_button 'Your details'
    click_link_or_button 'Degree'
    expect(page).to have_no_text('Change')
    visit candidate_interface_degree_country_path
    and_i_am_redirected_to_your_details_page
  end

  def and_candidate_can_not_edit_english_gcse
    click_link_or_button 'Your details'
    click_link_or_button 'English GCSE or equivalent'
    expect(page).to have_no_text('Change')
    visit candidate_interface_edit_gcse_english_grade_path
    and_i_am_redirected_to_your_details_page
  end

  def and_i_click_save_and_continue
    click_link_or_button 'Save and continue'
  end

  def and_i_am_redirected_to_your_details_page
    expect(page).to have_current_path candidate_interface_details_path
  end

  def and_candidate_can_not_delete_degrees
    expect(page).to have_no_text('Delete')
    visit candidate_interface_confirm_degree_destroy_path(@degree)
    and_i_am_redirected_to_your_details_page
  end
end
