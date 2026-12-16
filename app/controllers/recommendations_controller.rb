class RecommendationsController < ApplicationController
  def new
  end

  def create
    if missing_conditions?
      @error = "すべての条件を選択してください"
      return render :new
    end

    service = OpenaiService.new
    response = service.generate(
      mood: params[:mood],
      genre: params[:genre],
      style: params[:style],
      popularity: params[:popularity]
    )

    unless response[:success]
      @error = response[:error]
      return render :new
    end

    @recommendations = response[:response]

    youtube_service = YoutubeService.new
    videos_result = youtube_service.search(
      recommendations: @recommendations["recommendations"],
      genre: params[:genre]
    )

    @recommendations["recommendations"] = videos_result
  end

  private

  def missing_conditions?
    %i[mood genre style popularity].any? do |condition|
      params[condition].blank?
    end
  end
end
