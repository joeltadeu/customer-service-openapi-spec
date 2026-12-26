Feature: Document - Create, Update, Get by Id, Get All, Delete

  @CreatingDocument
  Scenario: Creating a Document
    * def customerResponse = call read('CustomerSteps.feature@CreateCustomer')
    * def customerId = customerResponse.response.id
    * def documentResponse = call read('DocumentSteps.feature@CreateDocument') ({ customerId: customerId, type: 'PASSPORT', documentNumber: 'FK937848U' })
    And match documentResponse.response.id == '#notnull'
    * call read('DocumentSteps.feature@DeleteDocument') ({ customerId: customerId, documentId: documentResponse.response.id })
    * call read('CustomerSteps.feature@DeleteCustomer') ({ id: customerId })

  @UpdatingDocument
  Scenario: Updating a Document
    * def customerResponse = call read('CustomerSteps.feature@CreateCustomer')
    * def customerId = customerResponse.response.id
    * def documentResponse = call read('DocumentSteps.feature@CreateDocument') ({ customerId: customerId, type: 'PASSPORT', documentNumber: 'FK937848U' })
    * def documentId = documentResponse.response.id
    * call read('DocumentSteps.feature@UpdateDocument') ({ customerId: customerId, documentId: documentId, type: 'PPS', documentNumber: 'R184728FB' })
    * def getResponse = call read('DocumentSteps.feature@GetDocumentById') ({ customerId: customerId, documentId: documentId })
    And match getResponse.response.type == 'PPS'
    And match getResponse.response.documentNumber == 'R184728FB'
    * call read('DocumentSteps.feature@DeleteDocument') ({ customerId: customerId, documentId: documentId })
    * call read('CustomerSteps.feature@DeleteCustomer') ({ id: customerId })

  @GettingDocument
  Scenario: Getting a Document
    * def customerResponse = call read('CustomerSteps.feature@CreateCustomer')
    * def customerId = customerResponse.response.id
    * def documentResponse = call read('DocumentSteps.feature@CreateDocument') ({ customerId: customerId, type: 'PASSPORT', documentNumber: 'FK937848U' })
    * def documentId = documentResponse.response.id
    * def getResponse = call read('DocumentSteps.feature@GetDocumentById') ({ customerId: customerId, documentId: documentId })
    And match getResponse.response.id == '#notnull'
    And match getResponse.response.type == 'PASSPORT'
    And match getResponse.response.documentNumber == 'FK937848U'
    * call read('DocumentSteps.feature@DeleteDocument') ({ customerId: customerId, documentId: documentId })
    * call read('CustomerSteps.feature@DeleteCustomer') ({ id: customerId })

  @DeletingDocument
  Scenario: Deleting a Document
    * def customerResponse = call read('CustomerSteps.feature@CreateCustomer')
    * def customerId = customerResponse.response.id
    * def documentResponse = call read('DocumentSteps.feature@CreateDocument') ({ customerId: customerId, type: 'PASSPORT', documentNumber: 'FK937848U' })
    * def documentId = documentResponse.response.id
    * call read('DocumentSteps.feature@DeleteDocument') ({ customerId: customerId, documentId: documentId })
    * call read('DocumentSteps.feature@GetDocumentByIdNotFound') ({ customerId: customerId, documentId: documentId })
    * call read('CustomerSteps.feature@DeleteCustomer') ({ id: customerId })

  @ListingDocuments
  Scenario: Listing Documents with a filter
    * def customerResponse = call read('CustomerSteps.feature@CreateCustomer')
    * def customerId = customerResponse.response.id
    * def documentResponse = call read('DocumentSteps.feature@CreateDocument') ({ customerId: customerId, type: 'PASSPORT', documentNumber: 'FK937848U' })
    * def documentsUrl = customerServiceUrl + uri.customer + '/' + customerId + uri.document
    Given url documentsUrl
    And param type = 'PASSPORT'
    When method GET
    Then status 200
    And match response.totalElements == 1
    And match response.content[0].id == documentResponse.response.id
    Given url documentsUrl
    And param type = 'PPS'
    When method GET
    Then status 200
    And match response.totalElements == 0
    * call read('CustomerSteps.feature@DeleteCustomer') ({ id: customerId })
