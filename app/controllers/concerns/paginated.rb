module Paginated
  extend ActiveSupport::Concern

  private

  def paginate_records(scope, per_page: 10)
    @total_records = scope.count
    @page = params[:page]&.to_i || 1
    @page = 1 if @page < 1
    @per_page = per_page
    @total_pages = @total_records > 0 ? (@total_records.to_f / @per_page).ceil : 1
    @total_pages = 1 if @total_pages < 1
    @page = @total_pages if @page > @total_pages

    offset = (@page - 1) * @per_page
    scope.limit(@per_page).offset(offset)
  end
end
