Feature: Address - Create, Update, Get by Id, Get All, Delete

  @CreatingAddress
  Scenario: Creating an Address
    * def customerResponse = call read('CustomerSteps.feature@CreateCustomer')
    * def customerId = customerResponse.response.id
    * def addressResponse = call read('AddressSteps.feature@CreateAddress') ({ customerId: customerId, street: 'Tamarisk, Piperstown Road', complement: '110', city: 'Dublin', county: 'County Dublin', country: 'Ireland', eircode: 'D24EHN2' })
    And match addressResponse.response.id == '#notnull'
    * call read('AddressSteps.feature@DeleteAddress') ({ customerId: customerId, addressId: addressResponse.response.id })
    * call read('CustomerSteps.feature@DeleteCustomer') ({ id: customerId })

  @UpdatingAddress
  Scenario: Updating an Address
    * def customerResponse = call read('CustomerSteps.feature@CreateCustomer')
    * def customerId = customerResponse.response.id
    * def addressResponse = call read('AddressSteps.feature@CreateAddress') ({ customerId: customerId, street: 'Tamarisk, Piperstown Road', complement: '110', city: 'Dublin', county: 'County Dublin', country: 'Ireland', eircode: 'D24EHN2' })
    * def addressId = addressResponse.response.id
    * call read('AddressSteps.feature@UpdateAddress') ({ customerId: customerId, addressId: addressId, street: 'Advance business park, M50', complement: '115', city: 'Fingal', county: 'County Dublin', country: 'Ireland', eircode: 'K67XF78' })
    * def getResponse = call read('AddressSteps.feature@GetAddressById') ({ customerId: customerId, addressId: addressId })
    And match getResponse.response.street == 'Advance business park, M50'
    And match getResponse.response.complement == '115'
    And match getResponse.response.city == 'Fingal'
    And match getResponse.response.eircode == 'K67XF78'
    * call read('AddressSteps.feature@DeleteAddress') ({ customerId: customerId, addressId: addressId })
    * call read('CustomerSteps.feature@DeleteCustomer') ({ id: customerId })

  @GettingAddress
  Scenario: Getting an Address
    * def customerResponse = call read('CustomerSteps.feature@CreateCustomer')
    * def customerId = customerResponse.response.id
    * def addressResponse = call read('AddressSteps.feature@CreateAddress') ({ customerId: customerId, street: 'Tamarisk, Piperstown Road', complement: '110', city: 'Dublin', county: 'County Dublin', country: 'Ireland', eircode: 'D24EHN2' })
    * def addressId = addressResponse.response.id
    * def getResponse = call read('AddressSteps.feature@GetAddressById') ({ customerId: customerId, addressId: addressId })
    And match getResponse.response.id == '#notnull'
    And match getResponse.response.street == 'Tamarisk, Piperstown Road'
    * call read('AddressSteps.feature@DeleteAddress') ({ customerId: customerId, addressId: addressId })
    * call read('CustomerSteps.feature@DeleteCustomer') ({ id: customerId })

  @DeletingAddress
  Scenario: Deleting an Address
    * def customerResponse = call read('CustomerSteps.feature@CreateCustomer')
    * def customerId = customerResponse.response.id
    * def addressResponse = call read('AddressSteps.feature@CreateAddress') ({ customerId: customerId, street: 'Tamarisk, Piperstown Road', complement: '110', city: 'Dublin', county: 'County Dublin', country: 'Ireland', eircode: 'D24EHN2' })
    * def addressId = addressResponse.response.id
    * call read('AddressSteps.feature@DeleteAddress') ({ customerId: customerId, addressId: addressId })
    * call read('AddressSteps.feature@GetAddressByIdNotFound') ({ customerId: customerId, addressId: addressId })
    * call read('CustomerSteps.feature@DeleteCustomer') ({ id: customerId })

  @ListingAddresses
  Scenario: Listing Addresses with a filter
    * def customerResponse = call read('CustomerSteps.feature@CreateCustomer')
    * def customerId = customerResponse.response.id
    * def addressResponse = call read('AddressSteps.feature@CreateAddress') ({ customerId: customerId, street: 'Tamarisk, Piperstown Road', complement: '110', city: 'Dublin', county: 'County Dublin', country: 'Ireland', eircode: 'D24EHN2' })
    * def addresssUrl = customerServiceUrl + uri.customer + '/' + customerId + uri.address
    Given url addresssUrl
    And param city = 'Dublin'
    When method GET
    Then status 200
    And match response.totalElements == 1
    And match response.content[0].id == addressResponse.response.id
    Given url addresssUrl
    And param city = 'Cork'
    When method GET
    Then status 200
    And match response.totalElements == 0
    * call read('CustomerSteps.feature@DeleteCustomer') ({ id: customerId })
