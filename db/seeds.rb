# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end
Tag.create([
  { name: '禁煙' },
  { name: '個別空調' },
  { name: '水回り清潔' },
  { name: '壁薄め・騒音注意' },
  { name: 'ベッド硬め' },
  { name: 'ユニットバス' },
  { name: 'アメニティ持参推奨' },
  { name: 'Wi-Fi・電波サクサク' },
])