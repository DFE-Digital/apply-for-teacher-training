require 'rails_helper'

RSpec.describe 'Candidate edits their ENIC statement after submission' do
  include CandidateHelper

  scenario 'Candidate changes their ENIC statement to obtained' do
    given_i_am_signed_in_with_one_login
    and_have_a_submitted_application
    and_i_have_a_maths_wassce(enic_reason: 'waiting')
    and_i_click_on_the_maths_gcse_link
    then_i_see_the_maths_gcse_review_page
    and_i_see_the_stored_qualification_details(enic_statement: "I'm waiting for it to arrive")
    and_i_only_see_an_change_link_for_the_enic_statement

    when_i_click_on_the_change_enic_statement_link
    then_i_see_the_edit_enic_statement_form_page

    when_i_select_i_have_a_statement_of_comparability
    and_i_click_on_save_and_continue
    then_i_see_the_enic_details_form_page

    when_i_fill_in_the_enic_details_form
    and_i_click_on_save_and_continue
    then_i_see_the_maths_gcse_review_page
    and_the_maths_gcse_enic_has_been_updated
    and_i_can_not_see_a_change_link_for_the_enic_statement
  end

  scenario 'Candidate can not change their ENIC statement if it has already been obtained' do
    given_i_am_signed_in_with_one_login
    and_have_a_submitted_application
    and_i_have_a_maths_wassce(
      enic_reason: 'obtained',
      enic_reference: '123456789',
      comparable_uk_qualification: 'GCSE (grades A*-C / 9-4)',
    )
    and_i_click_on_the_maths_gcse_link
    then_i_see_the_maths_gcse_review_page
    and_i_see_the_stored_qualification_details(
      enic_statement: 'Yes, I have a statement of comparability',
      enic_reference: '123456789',
      comparable_uk_qualification: 'GCSE (grades A*-C / 9-4)',
    )
    and_i_can_not_see_a_change_link_for_the_enic_statement
  end

private

  def and_i_have_a_maths_wassce(enic_reason:, enic_reference: nil, comparable_uk_qualification: nil)
    @maths_gsce = create(:gcse_qualification, :non_uk, application_form: @application_form, subject: 'maths',
                                                       non_uk_qualification_type: 'WAEC, WASSCE (West African Senior School Certificate Examination)', grade: 'B2',
                                                       institution_country: 'GH', award_year: 2017, not_completed_explanation: nil,
                                                       enic_reason:, enic_reference:, comparable_uk_qualification:)

    @application_form.reload
    current_candidate.reload

    visit candidate_interface_details_path
  end

  def and_have_a_submitted_application
    @application_form = create(:completed_application_form, candidate: current_candidate)
    @application_choice = create(:application_choice, :awaiting_provider_decision, application_form: @application_form)
  end

  def and_i_click_on_the_maths_gcse_link
    click_link_or_button 'Maths GCSE or equivalent'
  end

  def then_i_see_the_maths_gcse_review_page
    expect(page).to have_text 'Check your maths GCSE or equivalent'
  end

  def and_i_see_the_stored_qualification_details(enic_statement:, enic_reference: nil, comparable_uk_qualification: nil)
    expect(page).to have_text 'Qualification from outside the UK that is equivalent to a GCSE'
    expect(page).to have_text 'Ghana'
    expect(page).to have_text 'WAEC, WASSCE (West African Senior School Certificate Examination)'
    expect(page).to have_text 'B2'
    expect(page).to have_text(enic_statement)
    expect(page).to have_text(enic_reference) if enic_reference
    expect(page).to have_text(comparable_uk_qualification) if comparable_uk_qualification
    expect(page).to have_text '2017'
  end

  def and_i_only_see_an_change_link_for_the_enic_statement
    expect(page).to have_no_link('Change qualification from outside the UK')
    expect(page).to have_no_link('Change the country that you studied in')
    expect(page).to have_no_link('Change qualification for WAEC, WASSCE (West African Senior School Certificate Examination), maths')
    expect(page).to have_no_link('Change grade for WAEC, WASSCE (West African Senior School Certificate Examination), maths')
    expect(page).to have_no_link('Change year awarded for WAEC, WASSCE (West African Senior School Certificate Examination), maths')

    expect(page).to have_link('Change UK ENIC statement')
  end

  def when_i_click_on_the_change_enic_statement_link
    click_link_or_button 'Change UK ENIC statement'
  end

  def then_i_see_the_edit_enic_statement_form_page
    expect(page).to have_current_path candidate_interface_gcse_details_edit_enic_path(subject: 'maths', 'return-to' => 'application-review')
    expect(page).to have_element(:h1, text: 'Show how your maths qualification compares to a UK one')
    expect(page).to have_text 'Do you have a statement of comparability from UK ENIC'

    expect(page).to have_field('Yes, I have a statement of comparability', type: 'radio', checked: false)
    expect(page).to have_field("I'm waiting for it to arrive", type: 'radio', checked: true)
    expect(page).to have_field('I will apply for one in the future', type: 'radio', checked: false)
    expect(page).to have_field('I do not need a statement of comparability', type: 'radio', checked: false)
  end

  def when_i_select_i_have_a_statement_of_comparability
    choose 'Yes, I have a statement of comparability'
  end

  def and_i_click_on_save_and_continue
    click_on 'Save and continue'
  end

  def then_i_see_the_enic_details_form_page
    expect(page).to have_current_path candidate_interface_edit_gcse_maths_statement_comparability_path(subject: 'maths')
    expect(page).to have_element(:h1, text: 'Enter the UK ENIC reference number for your maths qualification')
    expect(page).to have_field('UK ENIC reference number', type: 'text')
    expect(page).to have_element(:legend, text: 'Select the comparable UK qualification')
    expect(page).to have_field('GCSE (grades A* to C or 9 to 4)', type: 'radio')
    expect(page).to have_field('Between GCSE and GCE AS level', type: 'radio')
    expect(page).to have_field('GCE Advanced Subsidiary (AS) level', type: 'radio')
    expect(page).to have_field('GCE Advanced (A) level', type: 'radio')
  end

  def when_i_fill_in_the_enic_details_form
    fill_in 'UK ENIC reference number', with: '123456789'
    choose 'GCSE (grades A* to C or 9 to 4)'
  end

  def and_the_maths_gcse_enic_has_been_updated
    expect(page).to have_text 'Qualification from outside the UK that is equivalent to a GCSE'
    expect(page).to have_text 'Ghana'
    expect(page).to have_text 'WAEC, WASSCE (West African Senior School Certificate Examination)'
    expect(page).to have_text 'B2'
    expect(page).to have_no_text "I'm waiting for it to arrive"
    expect(page).to have_text 'Yes, I have a statement of comparability'
    expect(page).to have_text('123456789')
    expect(page).to have_text('GCSE (grades A*-C / 9-4)')
    expect(page).to have_text '2017'
  end

  def and_i_can_not_see_a_change_link_for_the_enic_statement
    expect(page).to have_no_link('Change qualification from outside the UK')
    expect(page).to have_no_link('Change the country that you studied in')
    expect(page).to have_no_link('Change qualification for WAEC, WASSCE (West African Senior School Certificate Examination), maths')
    expect(page).to have_no_link('Change grade for WAEC, WASSCE (West African Senior School Certificate Examination), maths')
    expect(page).to have_no_link('Change year awarded for WAEC, WASSCE (West African Senior School Certificate Examination), maths')

    expect(page).to have_no_link('Change UK ENIC statement')
  end
end
