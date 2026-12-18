class AddCospaToTweets < ActiveRecord::Migration[8.1]
  def change
    add_column :tweets, :cospa, :string
  end
end
