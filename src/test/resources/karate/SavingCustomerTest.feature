Feature: Customer - Create, Update, Get by Id, Get All, Delete

    Background:
      * url customerServiceUrl
      * def customer_url = customerServiceUrl + uri.customer
  
    @CreatingCustomer
    Scenario: Creating a Customer
        * def customerResponse = call read('CustomerSteps.feature@CreateCustomer')
        And match customerResponse.response.id == '#notnull'
        * call read('CustomerSteps.feature@DeleteCustomer') ({ id: customerResponse.response.id })

    @UpdatingCustomer
    Scenario: Updating a Customer
        * def customerCreateResponse = call read('CustomerSteps.feature@CreateCustomer')
        And match customerCreateResponse.response.id == '#notnull'
        * def customerId = customerCreateResponse.response.id
        * call read('CustomerSteps.feature@UpdateCustomer') ({ id: customerId, firstName: 'Karate', lastName: 'Customer', email: 'karate.customer@gmail.com' })
        * def customerGetResponse = call read('CustomerSteps.feature@GetCustomerById') ({ id: customerId })
        And match customerGetResponse.response.firstName == 'Karate'
        And match customerGetResponse.response.lastName == 'Customer'
        * call read('CustomerSteps.feature@DeleteCustomer') ({ id: customerId })

    @GettingCustomer
    Scenario: Getting a Customer
        * def customerCreateResponse = call read('CustomerSteps.feature@CreateCustomer')
        And match customerCreateResponse.response.id == '#notnull'
        * def customerGetResponse = call read('CustomerSteps.feature@GetCustomerById') ({ id: customerCreateResponse.response.id })
        * call read('CustomerSteps.feature@DeleteCustomer') ({ id: customerGetResponse.response.id })

    @DeletingCustomer
    Scenario: Deleting a Customer
        * def customerCreateResponse = call read('CustomerSteps.feature@CreateCustomer')
        And match customerCreateResponse.response.id == '#notnull'
        * print customerCreateResponse
        * def customerId = customerCreateResponse.response.id
        * call read('CustomerSteps.feature@DeleteCustomer') ({ id: customerId })
        * def customerGetResponse = call read('CustomerSteps.feature@GetCustomerByIdNotFound') ({ id: customerId })

    @GetCustomerList
    Scenario: Get Customer List
        * def customerCreateResponse = call read('CustomerSteps.feature@CreateCustomer')
        And match customerCreateResponse.response.id == '#notnull'
        Given url customer_url
        When method GET
        Then status 200
        And match each response.content[*] == '#notnull'
        And match each response.content[*] contains deep {id: '#number'}
        And match each response.content[*] contains deep {firstName: '#string'}
        And match each response.content[*] contains deep {lastName: '#string'}
        And match each response.content[*] contains deep {birthday: '#string'}
        * call read('CustomerSteps.feature@DeleteCustomer') ({ id: customerCreateResponse.response.id })