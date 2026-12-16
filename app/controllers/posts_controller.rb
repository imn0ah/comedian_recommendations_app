class PostsController < ApplicationController
  before_action :authenticate_user!, only: [ :new, :create, :edit, :update ]
  before_action :set_post, only: [ :edit, :update ]

  def index
    @comedians = Comedian.recently_posted
  end

  def new
    @post = Post.new
  end

  def create
    ActiveRecord::Base.transaction do
      @post = current_user.posts.build(post_params)

      comedian = Comedian.find_or_create_by!(name: params[:comedian_name])
      @post.comedian = comedian

      @post.save!
    end

    redirect_to posts_path, notice: "投稿しました"

    rescue ActiveRecord::RecordInvalid => e
      flash.now[:alert] = first_error_message(e.record)
      render :new, status: :unprocessable_entity
  end

  def edit
  end

  def update
    if @post.update(post_params)
      redirect_to comedian_path(@post.comedian_id), notice: "編集しました"
    else
      flash.now[:alert] = first_error_message(@post)
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def post_params
    params.require(:post).permit(:content)
  end

  def set_post
    @post = current_user.posts.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    redirect_to posts_path, alert: "指定された投稿は編集できません"
  end

  def first_error_message(record)
    record.errors.messages.values.flatten.first
  end
end
