class Admin::FeedsController < ApplicationController
  before_action :set_feed, only: [ :show, :edit, :update, :destroy, :sync, :test_connection ]

  def index
    @feeds = Feed.order(created_at: :desc)
  end

  def show
  end

  def new
    @feed = Feed.new
  end

  def create
    @feed = Feed.new(feed_params)

    if @feed.save
      redirect_to admin_feed_path(@feed), notice: "Feed created successfully."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @feed.update(feed_params)
      redirect_to admin_feed_path(@feed), notice: "Feed updated successfully."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @feed.destroy
    redirect_to admin_feeds_path, notice: "Feed deleted successfully."
  end

  def sync
    @feed.sync_now
    redirect_to admin_feed_path(@feed), notice: "Feed sync started."
  end

  def test_connection
    service = FeedSyncService.new(@feed)
    result = service.test_connection

    if result[:success]
      render json: { success: true, data: result[:data] }
    else
      render json: { success: false, error: result[:error] }, status: :unprocessable_entity
    end
  end

  private

  def set_feed
    @feed = Feed.find(params[:id])
  end

  def feed_params
    params.require(:feed).permit(:name, :api_url, :api_key, :active, :sync_frequency, :headers, :field_mappings)
  end
end
