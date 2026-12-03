require 'rails_helper'

RSpec.describe 'Provider generates test applications', run_jobs: false do
  include DfESignInHelpers

  scenario 'Provider user generates test applications on sandbox', :sandbox do
    given_i_am_a_provider_user_with_dfe_sign_in
    and_i_am_permitted_to_see_applications_for_my_provider
    and_i_sign_in_to_the_provider_interface

    then_i_see_guidance_that_i_need_an_open_course
    and_i_do_not_see_the_generate_button

    when_my_provider_has_an_open_course
    and_i_visit_the_applications_page
    then_i_see_the_generate_button

    when_i_click_on_generate
    then_i_see_that_the_job_has_been_scheduled
    and_test_applications_are_queued_for_my_open_course
  end

  scenario 'Provider user does not see the sandbox feature outside of sandbox', sandbox: false do
    given_i_am_a_provider_user_with_dfe_sign_in
    and_i_am_permitted_to_see_applications_for_my_provider
    and_my_provider_has_an_open_course
    and_i_sign_in_to_the_provider_interface

    then_i_do_not_see_the_sandbox_feature
  end

  def given_i_am_a_provider_user_with_dfe_sign_in
    provider_exists_in_dfe_sign_in
  end

  def and_i_am_permitted_to_see_applications_for_my_provider
    provider_user_exists_in_apply_database
    @provider = Provider.find_by(code: 'ABC')
  end

  def then_i_see_guidance_that_i_need_an_open_course
    expect(page).to have_text 'Sandbox feature'
    expect(page).to have_text 'To generate applications you will need at least one published course in the current cycle.'
  end

  def and_i_do_not_see_the_generate_button
    expect(page).to have_no_button 'Generate applications'
  end

  def when_my_provider_has_an_open_course
    @course = create(:course, :open, provider: @provider)
    create(:course_option, course: @course)
  end
  alias_method :and_my_provider_has_an_open_course, :when_my_provider_has_an_open_course

  def and_i_visit_the_applications_page
    visit provider_interface_applications_path
  end

  def then_i_see_the_generate_button
    expect(page).to have_text 'This task creates 100 new applications for your providers. Each application has one course choice, taken from your open courses.'
    expect(page).to have_button 'Generate applications'
  end

  def when_i_click_on_generate
    click_link_or_button 'Generate applications'
  end

  def then_i_see_that_the_job_has_been_scheduled
    expect(page).to have_current_path(provider_interface_applications_path)
    expect(page).to have_text 'A job to generate test applications has been scheduled. This could take a few minutes.'
  end

  def and_test_applications_are_queued_for_my_open_course
    expect(GenerateTestApplicationsForCourses).to have_been_enqueued
      .with([@course.id], 1, false, false, false, false)
      .exactly(100).times
  end

  def then_i_do_not_see_the_sandbox_feature
    expect(page).to have_no_text 'Sandbox feature'
    expect(page).to have_no_button 'Generate applications'
  end
end
