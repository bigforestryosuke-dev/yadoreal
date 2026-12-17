class Tweet < ApplicationRecord
  belongs_to :user
  has_many :likes, dependent: :destroy
  has_many :liked_users, through: :likes, source: :user
  has_many :tweet_tag_relations, dependent: :destroy
  has_many :tags, through: :tweet_tag_relations, dependent: :destroy
  has_many_attached :images

  validate :validate_images_count

  private

  def validate_images_count
    if images.attachments.size > 4
      errors.add(:images, "は最大4枚までアップロードできます")
    end
  end
end