class CreateTweets < ActiveRecord::Migration[8.1]
  def change
    create_table :tweets do |t|
      t.string :title
      t.string :area
      t.integer :price
      t.text :body

      t.timestamps
    end
  end
end
