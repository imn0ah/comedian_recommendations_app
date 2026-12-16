class Comedian < ApplicationRecord
    has_many :posts
    validates :name, presence: { message: "芸人名を入力してください" }, uniqueness: true
    scope :recently_posted, -> {
        joins(:posts)
            .group("comedians.id")
            .order(Arel.sql("MAX(posts.created_at) DESC"))
    }
end
