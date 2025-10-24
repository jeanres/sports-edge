class Admin::UsersController < ApplicationController
  def index
    @users = User.all.order(created_at: :desc).limit(100)
    @total_users = User.count
    @total_balance = User.sum(:balance)
  end
end
