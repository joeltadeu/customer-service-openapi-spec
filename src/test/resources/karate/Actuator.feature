Feature: String boot Actuator check

  Scenario: actuator available
    * url customerServiceUrl
    Given path '/actuator'
    When method GET
    Then status 200
