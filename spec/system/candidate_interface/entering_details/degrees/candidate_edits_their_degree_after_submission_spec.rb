require 'rails_helper'

RSpec.describe 'Candidate edits their degree after submission' do
  include CandidateHelper

  scenario 'Candidate edits their predicted grade', :with_cache do
    given_i_am_signed_in_with_one_login
    and_i_have_a_degree_with_a_predicted_grade
    and_i_have_a_submitted_application
    and_i_am_on_my_details_page
    when_i_click_on_degree
    then_i_see_the_degree_review_page(predicted_grade: true, grade: 'Upper second')
    and_i_can_see_a_link_to_change_the_completed_status_of_the_degree

    when_i_click_on_change_the_completed_status_of_the_degree
    then_i_see_the_completed_status_form_page

    when_i_choose_yes
    and_i_click_on_save_and_continue
    then_i_see_the_grade_form_page

    when_i_select_a_grade
    and_i_click_on_save_and_continue
    then_i_see_the_degree_review_page(predicted_grade: false, grade: 'First-class honours')
  end

  scenario 'Candidate can not edit their achieved grade after submission', :with_cache do
    given_i_am_signed_in_with_one_login
    and_i_have_a_degree_with_an_achieved_grade
    and_i_have_a_submitted_application
    and_i_am_on_my_details_page
    when_i_click_on_degree
    then_i_see_the_degree_review_page(predicted_grade: false, grade: 'Upper second')
    and_i_can_not_see_a_link_to_change_the_completed_status_of_the_degree
  end

private

  def and_i_have_a_degree_with_a_predicted_grade
    current_candidate.current_application.destroy!
    @application_form = create(:completed_application_form, candidate: current_candidate)
    @degree = create(
      :degree_qualification,
      qualification_type: 'Bachelor of Arts in Architecture',
      qualification_level: 'bachelor',
      subject: 'Building Design',
      institution_name: 'University of Bristol',
      grade: 'Upper second',
      predicted_grade: true,
      start_year: '2005',
      award_year: '2008',
      application_form: @application_form,
    )
  end

  def and_i_have_a_degree_with_an_achieved_grade
    current_candidate.current_application.destroy!
    @application_form = create(:completed_application_form, candidate: current_candidate)
    @degree = create(
      :degree_qualification,
      qualification_type: 'Bachelor of Arts in Architecture',
      qualification_level: 'bachelor',
      subject: 'Building Design',
      institution_name: 'University of Bristol',
      grade: 'Upper second',
      predicted_grade: false,
      start_year: '2005',
      award_year: '2008',
      application_form: @application_form,
    )
  end

  def and_i_have_a_submitted_application
    @application_choice = create(:application_choice, :awaiting_provider_decision, application_form: @application_form)
  end

  def and_i_am_on_my_details_page
    visit candidate_interface_details_path
  end

  def when_i_click_on_degree
    click_on 'Degree'
  end

  def then_i_see_the_degree_review_page(grade:, predicted_grade: true)
    expect(page).to have_current_path(candidate_interface_degree_review_path)
    expect(page).to have_element(:h1, text: 'Check your degree')

    within('.app-summary-card') do
      expect(page).to have_element(:dt, text: 'Country')
      expect(page).to have_element(:dd, text: 'United Kingdom')
      expect(page).to have_element(:dt, text: 'Degree type')
      expect(page).to have_element(:dd, text: 'Bachelor’s degree')
      expect(page).to have_element(:dt, text: 'Type of bachelor’s degree')
      expect(page).to have_element(:dd, text: 'Bachelor of Arts in Architecture')
      expect(page).to have_element(:dt, text: 'Subject')
      expect(page).to have_element(:dd, text: 'Building Design')
      expect(page).to have_element(:dt, text: 'Awarded by')
      expect(page).to have_element(:dd, text: 'University of Bristol')
      expect(page).to have_element(:dt, text: 'Have you completed this degree?')
      expect(page).to have_element(:dd, text: predicted_grade ? 'No' : 'Yes')
      expect(page).to have_element(:dt, text: predicted_grade ? 'Predicted grade' : 'Grade')
      expect(page).to have_element(:dd, text: grade)
      expect(page).to have_element(:dt, text: 'Start year')
      expect(page).to have_element(:dd, text: '2005')
      expect(page).to have_element(:dt, text: 'Graduation year')
      expect(page).to have_element(:dd, text: '2008')
    end
  end

  def and_i_can_see_a_link_to_change_the_completed_status_of_the_degree
    expect(page).to have_link(
      "Change completion status for #{@degree.qualification_type}, #{@degree.subject}, #{@degree.institution_name}, #{@degree.award_year}",
      href: candidate_interface_degree_edit_path(@degree.id, :completed),
    )
  end

  def when_i_click_on_change_the_completed_status_of_the_degree
    click_on "Change completion status for #{@degree.qualification_type}, #{@degree.subject}, #{@degree.institution_name}, #{@degree.award_year}"
  end

  def then_i_see_the_completed_status_form_page
    expect(page).to have_current_path(candidate_interface_degree_completed_path)
    expect(page).to have_element(:h1, text: 'Have you completed your degree?')

    expect(page).to have_field('Yes', type: 'radio', checked: false)
    expect(page).to have_field('No, I am studying for my degree', type: 'radio', checked: true)
  end

  def when_i_choose_yes
    choose 'Yes'
  end

  def and_i_click_on_save_and_continue
    click_on 'Save and continue'
  end

  def then_i_see_the_grade_form_page
    expect(page).to have_current_path(candidate_interface_degree_grade_path)
    expect(page).to have_element(:h1, text: 'What grade is your degree?')

    expect(page).to have_field('First-class honours', type: 'radio', checked: false)
    expect(page).to have_field('Upper second-class honours (2:1)', type: 'radio', checked: false)
    expect(page).to have_field('Lower second-class honours (2:2)', type: 'radio', checked: false)
    expect(page).to have_field('Third-class honours', type: 'radio', checked: false)
    expect(page).to have_field('Pass', type: 'radio', checked: false)
    expect(page).to have_field('Other', type: 'radio', checked: false)
  end

  def when_i_select_a_grade
    choose 'First-class honours'
  end

  def and_i_can_not_see_a_link_to_change_the_completed_status_of_the_degree
    expect(page).to have_no_link(
      "Change completion status for #{@degree.qualification_type}, #{@degree.subject}, #{@degree.institution_name}, #{@degree.award_year}",
      href: candidate_interface_degree_edit_path(@degree.id, :completed),
    )
  end
end
