module ApplicationHelper
  def format_currency(amount)
    # Format number with thousand separators
    amount.to_f.round(2).to_s.reverse.gsub(/(\d{3})(?=\d)/, '\\1,').reverse
  end
end
