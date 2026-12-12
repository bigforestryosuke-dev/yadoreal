class TweetsController < ApplicationController
  before_action :authenticate_user!, only: [:new, :create, :edit, :update, :destroy]

  def index
    @tweets = Tweet.all.order(created_at: :desc)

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
    tweet = Tweet.new(tweet_params)
    tweet.user_id = current_user.id
    if tweet.save
      redirect_to action: "index"
    else
      redirect_to action: "new"
    end
  end

  def show
    @tweet = Tweet.find(params[:id])
    if @tweet.title.present?
      @same_hotel_tweets = Tweet.includes(:user, :tags).where(title: @tweet.title).order(created_at: :desc)
    else
      @same_hotel_tweets = Tweet.includes(:user, :tags).where(id: @tweet.id)
    end
    @average_price = @same_hotel_tweets.where.not(price: nil).average(:price)&.round
  end

  def edit
    @tweet = Tweet.find(params[:id])
  end

  def update
    tweet = Tweet.find(params[:id])
    if tweet.update(tweet_params)
      redirect_to action: "show", id: tweet.id
    else
      redirect_to action: "edit", id: tweet.id
    end
  end

  def destroy
    tweet = Tweet.find(params[:id])
    tweet.destroy
    redirect_to action: :index
  end

  private

  def tweet_params
    params.require(:tweet).permit(:title, :area, :price, :body, :image, tag_ids: [])
  end
end