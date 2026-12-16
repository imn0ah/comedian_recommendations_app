class ComediansController < ApplicationController
  def show
    @comedian = Comedian.find(params[:id])
    @posts = @comedian.posts.recent
  end
end
