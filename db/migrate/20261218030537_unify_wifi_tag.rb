class UnifyWifiTag < ActiveRecord::Migration[8.1]
  class MigrationTag < ActiveRecord::Base
    self.table_name = "tags"
  end

  class MigrationTweetTagRelation < ActiveRecord::Base
    self.table_name = "tweet_tag_relations"
  end

  def up
    target_tag = MigrationTag.find_or_create_by!(name: "Wi-Fi強め")
    old_names = ["Wi-Fi・電波サクサク", "Wi-Fi電波サクサク", "Wi-Fiサクサク", "WIFI強め", "wifi強め"]

    MigrationTag.where(name: old_names).where.not(id: target_tag.id).find_each do |old_tag|
      MigrationTweetTagRelation.where(tag_id: old_tag.id).find_each do |rel|
        if MigrationTweetTagRelation.exists?(tweet_id: rel.tweet_id, tag_id: target_tag.id)
          rel.destroy!
        else
          rel.update!(tag_id: target_tag.id)
        end
      end
      old_tag.destroy!
    end
  end

  def down
  end
end