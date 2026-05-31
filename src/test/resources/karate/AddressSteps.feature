Feature: Address Step Definitions

  Background:
    * url customerServiceUrl
    * def customer_url = customerServiceUrl + uri.customer

  @CreateAddress
  @ignore
  Scenario: Insert Address
    * def req = read('data/address_request.json')
    * req.street = street
    * req.complement = complement
    * req.city = city
    * req.county = county
    * req.country = country
    * req.eircode = eircode
    Given url customer_url + '/' + customerId + uri.address
    And header Content-Type = 'application/json'
    And request req
    When method POST
    Then status 201

  @UpdateAddress
  @ignore
  Scenario: Update Address
    * def req = read('data/address_request.json')
    * req.street = street
    * req.complement = complement
    * req.city = city
    * req.county = county
    * req.country = country
    * req.eircode = eircode
    Given url customer_url + '/' + customerId + uri.address + '/' + addressId
    And header Content-Type = 'application/json'
    And request req
    When method PUT
    Then status 200

  @GetAddressById
  @ignore
  Scenario: Get Address By Id
    Given url customer_url + '/' + customerId + uri.address + '/' + addressId
    When method GET
    Then status 200
    * print response

  @GetAddressByIdNotFound
  @ignore
  Scenario: Get Address By Id Not Found
    Given url customer_url + '/' + customerId + uri.address + '/' + addressId
    When method GET
    Then status 404

  @DeleteAddress
  @ignore
  Scenario: Delete Address
    Given url customer_url + '/' + customerId + uri.address + '/' + addressId
    When method DELETE
    Then status 204
