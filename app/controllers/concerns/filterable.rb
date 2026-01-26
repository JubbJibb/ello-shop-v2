module Filterable
  extend ActiveSupport::Concern

  private

  def parse_date_range
    @start_date = params[:start_date].present? ? Date.parse(params[:start_date]) : nil
    @end_date = params[:end_date].present? ? Date.parse(params[:end_date]) : nil
  rescue ArgumentError
    @start_date = nil
    @end_date = nil
  end

  def apply_date_filter(scope, date_column = :created_at)
    return scope unless @start_date || @end_date

    if @start_date && @end_date
      scope.where(date_column => @start_date.beginning_of_day..@end_date.end_of_day)
    elsif @start_date
      scope.where("#{date_column} >= ?", @start_date.beginning_of_day)
    elsif @end_date
      scope.where("#{date_column} <= ?", @end_date.end_of_day)
    end
  end
end
