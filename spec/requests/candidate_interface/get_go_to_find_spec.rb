require 'rails_helper'

RSpec.describe 'GET course_choices/go_to_find' do
  include Devise::Test::IntegrationHelpers

  let(:candidate) { create(:candidate) }

  before do
    sign_in candidate
  end

  context 'mid_cycle', time: mid_cycle do
    it 'is a successful request mid cycle' do
      get candidate_interface_course_choices_go_to_find_explanation_path

      expect(response).to have_http_status(:success)
    end

    context 'when the candidate previously answered that they know the course' do
      before do
        allow(Rails).to receive(:cache).and_return(ActiveSupport::Cache::MemoryStore.new)
      end

      it 'is a successful request' do
        post candidate_interface_course_choices_do_you_know_the_course_path,
             params: { do_you_know_the_course: { answer: 'yes' } }

        get candidate_interface_course_choices_go_to_find_explanation_path

        expect(response).to have_http_status(:success)
      end
    end
  end

  context 'after_apply_deadline', time: after_apply_deadline do
    it 'redirects after the apply deadline' do
      get candidate_interface_course_choices_go_to_find_explanation_path

      expect(response).to have_http_status(:redirect)
    end
  end
end
