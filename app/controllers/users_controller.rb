class UsersController < ApplicationController
  def show
    @user = User.find(params[:id])
    @my_tweets = @user.tweets.order(created_at: :desc)
    @liked_tweets = Tweet.joins(:likes).where(likes: { user_id: @user.id }).order("likes.created_at DESC")
    @received_likes_count = Like.joins(:tweet).where(tweets: { user_id: @user.id }).count
  end
end