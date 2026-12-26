package br.com.customer.web.exception.handler;

import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.when;
import static org.springframework.http.MediaType.APPLICATION_JSON;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.header;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import br.com.customer.config.MapperConfig;
import br.com.customer.service.CustomerService;
import br.com.customer.web.controller.CustomerController;
import br.com.customer.web.exception.BadRequestException;
import br.com.customer.web.exception.ConflictException;
import br.com.customer.web.exception.DataNotFoundException;
import br.com.customer.web.exception.model.AttributeMessage;
import jakarta.validation.ConstraintDeclarationException;
import java.util.List;
import java.util.stream.Stream;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.Arguments;
import org.junit.jupiter.params.provider.MethodSource;
import org.junit.jupiter.params.provider.ValueSource;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.webmvc.test.autoconfigure.WebMvcTest;
import org.springframework.context.annotation.Import;
import org.springframework.dao.DataAccessResourceFailureException;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import org.springframework.test.web.servlet.MockMvc;

@WebMvcTest(CustomerController.class)
@Import(MapperConfig.class)
public class ControllerExceptionHandlerTest {

  @Autowired private MockMvc mockMvc;

  @MockitoBean private CustomerService customerServiceMock;

  static Stream<Arguments> exceptions() {
    return Stream.of(
        Arguments.of(new DataIntegrityViolationException("message"), 400),
        Arguments.of(new ConstraintDeclarationException("message"), 400),
        Arguments.of(new IllegalArgumentException("message"), 400),
        Arguments.of(new DataNotFoundException("message"), 404),
        Arguments.of(new ConflictException("message"), 409));
  }

  @ParameterizedTest
  @MethodSource("exceptions")
  public void shouldMapExceptionToStatus(RuntimeException exception, int expected)
      throws Exception {
    when(customerServiceMock.findById(1L)).thenThrow(exception);

    mockMvc
        .perform(get("/v1/customers/1"))
        .andExpect(status().is(expected))
        .andExpect(jsonPath("code").value(expected))
        .andExpect(jsonPath("description").value("message"));
  }

  @Test
  public void shouldListAttributesOfBadRequestException() throws Exception {
    when(customerServiceMock.create(any()))
        .thenThrow(new BadRequestException(List.of(new AttributeMessage("birthday", "invalid"))));

    mockMvc
        .perform(
            post("/v1/customers")
                .contentType(APPLICATION_JSON)
                .content(
                    """
                    {"firstName": "Damian", "lastName": "Byrne", "birthday": "1981-04-21"}
                    """))
        .andExpect(status().isBadRequest())
        .andExpect(jsonPath("attributes[0].attribute").value("birthday"))
        .andExpect(jsonPath("attributes[0].errors[0]").value("invalid"));
  }

  @Test
  public void shouldListEachMissingField() throws Exception {
    mockMvc
        .perform(post("/v1/customers").contentType(APPLICATION_JSON).content("{}"))
        .andExpect(status().isBadRequest())
        .andExpect(jsonPath("description").value("Validation Exception"))
        .andExpect(jsonPath("attributes.length()").value(3));
  }

  @Test
  public void shouldRejectMalformedJson() throws Exception {
    mockMvc
        .perform(post("/v1/customers").contentType(APPLICATION_JSON).content("{"))
        .andExpect(status().isBadRequest());
  }

  @Test
  public void shouldHideDetailsOfUnexpectedErrors() throws Exception {
    when(customerServiceMock.findAll(any()))
        .thenThrow(new DataAccessResourceFailureException("SELECT c.* FROM customer"));

    mockMvc
        .perform(get("/v1/customers"))
        .andExpect(status().isInternalServerError())
        .andExpect(
            jsonPath("description").value("An error occurred while processing your request"));
  }

  @Test
  public void shouldKeepStatusOfSpringExceptions() throws Exception {
    mockMvc
        .perform(get("/v1/unknown"))
        .andExpect(status().isNotFound())
        .andExpect(jsonPath("code").value(404));
    mockMvc
        .perform(delete("/v1/customers"))
        .andExpect(status().isMethodNotAllowed())
        .andExpect(header().exists("Allow"));
  }

  @ParameterizedTest
  @ValueSource(strings = {"pageNumber=-1", "pageSize=0", "sortDirection=UP"})
  public void shouldRejectInvalidListParameters(String query) throws Exception {
    mockMvc.perform(get("/v1/customers?" + query)).andExpect(status().isBadRequest());
  }
}
