module UserManagement
  extend ActiveSupport::Concern

  included do
    before_action :set_user_or_create
  end

  private

  def set_user_or_create
    @user = User.first_or_create!(
      email: "demo@sportsedge.com",
      balance: 5000.0
    )
  rescue => e
    Rails.logger.error "Failed to set or create user: #{e.message}"
    @user = nil
  end
end

