# Ensure caxlsx is loaded for Excel exports
begin
  require 'caxlsx'
rescue LoadError
  begin
    require 'axlsx'
  rescue LoadError => e
    Rails.logger.warn "Could not load caxlsx/axlsx: #{e.message}"
  end
end
