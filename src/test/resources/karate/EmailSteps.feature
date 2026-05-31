Feature: Email Step Definitions

  Background:
    * url customerServiceUrl
    * def customer_url = customerServiceUrl + uri.customer

  @CreateEmail
  @ignore
  Scenario: Insert Email
    * def req = read('data/email_request.json')
    * req.type = type
    * req.email = email
    Given url customer_url + '/' + customerId + uri.email
    And header Content-Type = 'application/json'
    And request req
    When method POST
    Then status 201

  @UpdateEmail
  @ignore
  Scenario: Update Email
    * def req = read('data/email_request.json')
    * req.type = type
    * req.email = email
    Given url customer_url + '/' + customerId + uri.email + '/' + emailId
    And header Content-Type = 'application/json'
    And request req
    When method PUT
    Then status 200

  @GetEmailById
  @ignore
  Scenario: Get Email By Id
    Given url customer_url + '/' + customerId + uri.email + '/' + emailId
    When method GET
    Then status 200
    * print response

  @GetEmailByIdNotFound
  @ignore
  Scenario: Get Email By Id Not Found
    Given url customer_url + '/' + customerId + uri.email + '/' + emailId
    When method GET
    Then status 404

  @DeleteEmail
  @ignore
  Scenario: Delete Email
    Given url customer_url + '/' + customerId + uri.email + '/' + emailId
    When method DELETE
    Then status 204
