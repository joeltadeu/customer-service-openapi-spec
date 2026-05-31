Feature: Document Step Definitions

  Background:
    * url customerServiceUrl
    * def customer_url = customerServiceUrl + uri.customer

  @CreateDocument
  @ignore
  Scenario: Insert Document
    * def req = read('data/document_request.json')
    * req.type = type
    * req.documentNumber = documentNumber
    Given url customer_url + '/' + customerId + uri.document
    And header Content-Type = 'application/json'
    And request req
    When method POST
    Then status 201

  @UpdateDocument
  @ignore
  Scenario: Update Document
    * def req = read('data/document_request.json')
    * req.type = type
    * req.documentNumber = documentNumber
    Given url customer_url + '/' + customerId + uri.document + '/' + documentId
    And header Content-Type = 'application/json'
    And request req
    When method PUT
    Then status 200

  @GetDocumentById
  @ignore
  Scenario: Get Document By Id
    Given url customer_url + '/' + customerId + uri.document + '/' + documentId
    When method GET
    Then status 200
    * print response

  @GetDocumentByIdNotFound
  @ignore
  Scenario: Get Document By Id Not Found
    Given url customer_url + '/' + customerId + uri.document + '/' + documentId
    When method GET
    Then status 404

  @DeleteDocument
  @ignore
  Scenario: Delete Document
    Given url customer_url + '/' + customerId + uri.document + '/' + documentId
    When method DELETE
    Then status 204
