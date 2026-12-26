Feature: Email - Create, Update, Get by Id, Get All, Delete

  @CreatingEmail
  Scenario: Creating an Email
    * def customerResponse = call read('CustomerSteps.feature@CreateCustomer')
    * def customerId = customerResponse.response.id
    * def emailResponse = call read('EmailSteps.feature@CreateEmail') ({ customerId: customerId, type: 'WORK', email: 'jonh.coireall@tesco.ie' })
    And match emailResponse.response.id == '#notnull'
    * call read('EmailSteps.feature@DeleteEmail') ({ customerId: customerId, emailId: emailResponse.response.id })
    * call read('CustomerSteps.feature@DeleteCustomer') ({ id: customerId })

  @UpdatingEmail
  Scenario: Updating an Email
    * def customerResponse = call read('CustomerSteps.feature@CreateCustomer')
    * def customerId = customerResponse.response.id
    * def emailResponse = call read('EmailSteps.feature@CreateEmail') ({ customerId: customerId, type: 'WORK', email: 'jonh.coireall@tesco.ie' })
    * def emailId = emailResponse.response.id
    * call read('EmailSteps.feature@UpdateEmail') ({ customerId: customerId, emailId: emailId, type: 'PERSONAL', email: 'jonh.coireall@gmail.com' })
    * def getResponse = call read('EmailSteps.feature@GetEmailById') ({ customerId: customerId, emailId: emailId })
    And match getResponse.response.type == 'PERSONAL'
    And match getResponse.response.email == 'jonh.coireall@gmail.com'
    * call read('EmailSteps.feature@DeleteEmail') ({ customerId: customerId, emailId: emailId })
    * call read('CustomerSteps.feature@DeleteCustomer') ({ id: customerId })

  @GettingEmail
  Scenario: Getting an Email
    * def customerResponse = call read('CustomerSteps.feature@CreateCustomer')
    * def customerId = customerResponse.response.id
    * def emailResponse = call read('EmailSteps.feature@CreateEmail') ({ customerId: customerId, type: 'WORK', email: 'jonh.coireall@tesco.ie' })
    * def emailId = emailResponse.response.id
    * def getResponse = call read('EmailSteps.feature@GetEmailById') ({ customerId: customerId, emailId: emailId })
    And match getResponse.response.id == '#notnull'
    And match getResponse.response.type == 'WORK'
    And match getResponse.response.email == 'jonh.coireall@tesco.ie'
    * call read('EmailSteps.feature@DeleteEmail') ({ customerId: customerId, emailId: emailId })
    * call read('CustomerSteps.feature@DeleteCustomer') ({ id: customerId })

  @DeletingEmail
  Scenario: Deleting an Email
    * def customerResponse = call read('CustomerSteps.feature@CreateCustomer')
    * def customerId = customerResponse.response.id
    * def emailResponse = call read('EmailSteps.feature@CreateEmail') ({ customerId: customerId, type: 'WORK', email: 'jonh.coireall@tesco.ie' })
    * def emailId = emailResponse.response.id
    * call read('EmailSteps.feature@DeleteEmail') ({ customerId: customerId, emailId: emailId })
    * call read('EmailSteps.feature@GetEmailByIdNotFound') ({ customerId: customerId, emailId: emailId })
    * call read('CustomerSteps.feature@DeleteCustomer') ({ id: customerId })

  @ListingEmails
  Scenario: Listing Emails with a filter
    * def customerResponse = call read('CustomerSteps.feature@CreateCustomer')
    * def customerId = customerResponse.response.id
    * def emailResponse = call read('EmailSteps.feature@CreateEmail') ({ customerId: customerId, type: 'WORK', email: 'jonh.coireall@tesco.ie' })
    * def emailsUrl = customerServiceUrl + uri.customer + '/' + customerId + uri.email
    Given url emailsUrl
    And param type = 'WORK'
    When method GET
    Then status 200
    And match response.totalElements == 1
    And match response.content[0].id == emailResponse.response.id
    Given url emailsUrl
    And param type = 'PERSONAL'
    When method GET
    Then status 200
    And match response.totalElements == 0
    * call read('CustomerSteps.feature@DeleteCustomer') ({ id: customerId })
