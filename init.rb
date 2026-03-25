require 'redmine'
require 'net/http'
require 'json'
require 'base64'

$LOAD_PATH.unshift "#{File.dirname(__FILE__)}/lib"
require 'redmine_document_pdf_email'

Redmine::Plugin.register :redmine_document_pdf_email do
  name 'Document PDF & Email Plugin'
  author 'Redmine Plugin Developer'
  description 'Adds PDF export and email sending functionality for documents'
  version '1.0.0'
  url 'https://github.com/redmine/redmine_document_pdf_email'
  requires_redmine :version_or_higher => '5.0.0'
end
