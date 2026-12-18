class TweetsController < ApplicationController
  before_action :authenticate_user!, only: [:new, :create, :edit, :update, :destroy]

  def index
    @tweets = Tweet.includes(:tags, :likes).with_attached_images.order(created_at: :desc)

    # 1. 宿名・キーワード検索
    if params[:search].present?
      @tweets = @tweets.where("title LIKE ? OR body LIKE ?", "%#{params[:search]}%", "%#{params[:search]}%")
    end

    # 2. エリア絞り込み（熱海・箱根・沖縄）
    if params[:area].present?
      @tweets = @tweets.where(area: params[:area])
    end

    # 3. タグ絞り込み（選択されたタグをすべて含む投稿に絞る）
    if params[:tag_names].present?
      selected_tags = Array(params[:tag_names]).reject(&:blank?)
      selected_tags.each do |tag_name|
        @tweets = @tweets.where(id: Tweet.joins(:tags).where(tags: { name: tag_name }).select(:id))
      end
    end
  end

  def new
    @tweet = Tweet.new(title: params[:title], area: params[:area])
  end

  def create
    attrs = tweet_params
    attrs[:images] = Array(attrs[:images]).reject(&:blank?) if attrs.key?(:images)

    @tweet = Tweet.new(attrs)
    @tweet.user_id = current_user.id
    if @tweet.save
      redirect_to action: "index"
    else
      render :new, status: :unprocessable_entity
    end
  end

  def show
    @tweet = Tweet.with_attached_images.find(params[:id])
    if @tweet.title.present?
      @same_hotel_tweets = Tweet.includes(:user, :tags).where(title: @tweet.title).order(created_at: :desc)
    else
      @same_hotel_tweets = Tweet.includes(:user, :tags).where(id: @tweet.id)
    end
    @average_price = @same_hotel_tweets.where.not(price: nil).average(:price)&.round
  end

  def edit
    @tweet = Tweet.with_attached_images.find(params[:id])
  end

  def update
    @tweet = Tweet.find(params[:id])
    remove_ids = Array(params[:remove_image_ids]).map(&:to_i).reject(&:zero?)
    uploaded_images = Array(params.dig(:tweet, :images)).reject(&:blank?)

    remaining_count = @tweet.images.attachments.count { |att| !remove_ids.include?(att.id) }
    if remaining_count + uploaded_images.size > 4
      @tweet.errors.add(:images, "は合計4枚までです（現在#{remaining_count}枚残るため、あと#{[4 - remaining_count, 0].max}枚まで追加できます）")
      render :edit, status: :unprocessable_entity
      return
    end

    if @tweet.update(tweet_params.except(:images))
      if remove_ids.any?
        targets = @tweet.images.attachments.where(id: remove_ids).to_a
        targets.each do |att|
          blob = att.blob
          att.destroy
          if blob.present? && !ActiveStorage::Attachment.exists?(blob_id: blob.id)
            begin
              blob.purge
            rescue => e
              Rails.logger.error("[Image Purge Error] blob_id=#{blob.id} #{e.class}: #{e.message}")
            end
          end
        end
        @tweet.images.reload
      end

      if uploaded_images.any?
        @tweet.images.attach(uploaded_images)
      end

      redirect_to action: "show", id: @tweet.id
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    tweet = Tweet.find(params[:id])
    tweet.destroy
    redirect_to action: :index
  end

  private

  def tweet_params
    params.require(:tweet).permit(:title, :area, :price, :cospa, :body, images: [], tag_ids: [])
  end
end