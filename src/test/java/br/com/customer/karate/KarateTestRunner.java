package br.com.customer.karate;

import static org.assertj.core.api.Assertions.assertThat;
import static org.junit.jupiter.api.Assertions.assertEquals;

import br.com.customer.Application;
import io.karatelabs.core.Runner;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.SpringBootTest.WebEnvironment;
import org.springframework.core.env.Environment;
import org.springframework.test.context.ActiveProfiles;

@ActiveProfiles({"test"})
@SpringBootTest(
    webEnvironment = WebEnvironment.RANDOM_PORT,
    classes = {Application.class})
public class KarateTestRunner {

  @Autowired Environment environment;

  @Test
  public void testParallel() {
    System.setProperty("port", environment.getProperty("local.server.port"));

    var results =
        Runner.path(
                // "classpath:karate/Actuator.feature"
                "classpath:karate/SavingCustomerTest.feature",
                "classpath:karate/SavingAddressTest.feature",
                "classpath:karate/SavingEmailTest.feature",
                "classpath:karate/SavingDocumentTest.feature")
            .outputCucumberJson(true)
            .outputJunitXml(true)
            .parallel(4);

    assertThat(results.getFailedFeatures()).isEmpty();
    assertThat(results.getErrors()).isEmpty();
    assertEquals(0, results.getScenarioFailedCount());
  }
}
