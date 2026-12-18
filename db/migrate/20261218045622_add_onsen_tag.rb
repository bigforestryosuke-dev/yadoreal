class AddOnsenTag < ActiveRecord::Migration[8.1]
  class MigrationTag < ActiveRecord::Base
    self.table_name = "tags"
  end

  def up
    MigrationTag.find_or_create_by!(name: "大浴場 / 温泉")
  end

  def down
    # 投稿に紐付いている場合があるため自動削除は行いません
  end
end