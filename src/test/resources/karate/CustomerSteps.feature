Feature: Customer Step Definitions

  Background:
    * url customerServiceUrl
    * def customer_url = customerServiceUrl + uri.customer
    * def RandomData = Java.type('br.com.customer.util.RandomData')

  @CreateCustomer
  @ignore
  Scenario: Insert Customer
    * def req = read('data/customer_request.json')
    * req.firstName = RandomData.randomFirstName()
    * req.lastName = RandomData.randomLastName()
    Given url customer_url
    And request req
    When method POST
    Then status 201

  @CreateCustomerWithParams
  @ignore
  Scenario: Insert Customer With Params
    * def req = read('data/customer_request.json')
    * req.firstName = firstName
    * req.lastName = lastName
    Given url customer_url
    And request req
    When method POST
    Then status 201

  @GetCustomerById
  @ignore
  Scenario: Get Customer By Id
    Given url customer_url + '/' + id
    When method GET
    Then status 200
    And match response == '#notnull'
    * print response
    And match response contains deep {id: '#number'}
    And match response contains deep {firstName: '#string'}
    And match response contains deep {lastName: '#string'}
    And match response contains deep {birthday: '#string'}

  @GetCustomerByIdNotFound
  @ignore
  Scenario: Get Customer By Id Not Found
    Given url customer_url + '/' + id
    And header Authorization = authHeader
    When method GET
    Then status 404
    And match response == '#notnull'
    And match response contains deep {code: '#number'}
    And match response contains deep {status: '#string'}
    And match response contains deep {description: '#string'}

  @UpdateCustomer
  @ignore
  Scenario: Update Customer
    * def req = read('data/customer_request.json')
    * req.firstName = firstName
    * req.lastName = lastName
    Given url customer_url + '/' + id
    And request req
    When method PUT
    Then status 200

  @DeleteCustomer
  @ignore
  Scenario: Delete Customer
    Given url customer_url + '/' + id
    When method DELETE
    Then status 204