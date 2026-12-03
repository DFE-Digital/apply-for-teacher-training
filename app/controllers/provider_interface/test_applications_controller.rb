module ProviderInterface
  class ProviderInterface::TestApplicationsController < ProviderInterfaceController
    before_action :check_this_is_sandbox

    DEFAULT_APPLICATION_COUNT = 100
    DEFAULT_COURSES_COUNT = 1

    def create
      provider_ids = Course.where(
        provider: current_provider_user.providers,
      ).current_cycle.open.pluck(:provider_id).uniq

      applications_to_generate = DEFAULT_APPLICATION_COUNT / provider_ids.count

      current_provider_user.providers.where(id: provider_ids).find_each do |provider|
        GenerateTestApplicationsForProvider.new(
          provider:,
          courses_per_application: DEFAULT_COURSES_COUNT,
          count: applications_to_generate,
        ).call
      end

      flash[:success] = 'Scheduled a job to generate test applications - this might take a while!'
      redirect_to provider_interface_applications_path
    end

  private

    def check_this_is_sandbox
      return if HostingEnvironment.sandbox_mode?

      render_403
    end
  end
end
