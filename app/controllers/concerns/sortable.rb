module Sortable
  extend ActiveSupport::Concern

  private

  def parse_sort_params(default_column: 'created_at', default_direction: 'desc', valid_columns: [])
    @sort_by = params[:sort_by].presence || default_column
    @sort_direction = params[:sort_direction].presence || default_direction

    # Validate sort column
    if valid_columns.any? && !valid_columns.include?(@sort_by)
      @sort_by = default_column
    end

    # Validate sort direction
    @sort_direction = default_direction unless ['asc', 'desc'].include?(@sort_direction)
  end

  def apply_sorting(scope)
    scope.order("#{@sort_by} #{@sort_direction}")
  end
end
