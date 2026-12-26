package br.com.customer.persistence.repository;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;

import br.com.customer.openapi.model.AddressFilter;
import br.com.customer.openapi.model.CustomerFilter;
import br.com.customer.openapi.model.DocumentFilter;
import br.com.customer.openapi.model.EmailFilter;
import br.com.customer.persistence.entity.Address;
import br.com.customer.persistence.entity.Customer;
import br.com.customer.persistence.entity.Document;
import br.com.customer.persistence.entity.Email;
import br.com.customer.persistence.entity.enums.DocumentTypeEnum;
import br.com.customer.persistence.entity.enums.EmailTypeEnum;
import br.com.customer.web.exception.DataNotFoundException;
import java.time.LocalDate;
import java.util.List;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.transaction.annotation.Transactional;

/** Runs the real SQL on MySQL, on the rows that data.sql inserts. Each test is rolled back. */
@ActiveProfiles("test")
@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT)
@Transactional
public class RepositoryTest {

  private static final Long CUSTOMER_ID = 3L;

  @Autowired private CustomerRepository customerRepository;
  @Autowired private AddressRepository addressRepository;
  @Autowired private EmailRepository emailRepository;
  @Autowired private DocumentRepository documentRepository;

  @Test
  public void customer_shouldInsertUpdateAndDelete() {
    var customer =
        Customer.builder()
            .firstName("Maeve")
            .lastName("Byrne")
            .birthday(LocalDate.of(1990, 1, 31))
            .build();
    var id = customerRepository.insert(customer).getId();
    assertEquals(customer, customerRepository.findById(id));

    customer.setLastName("Walsh");
    customerRepository.update(customer);
    assertEquals("Walsh", customerRepository.findById(id).getLastName());

    customerRepository.delete(id);
    assertThrows(DataNotFoundException.class, () -> customerRepository.findById(id));
  }

  @Test
  public void customer_shouldFilterByName() {
    var filter = new CustomerFilter().firstName("Aoi").lastName("Murph");
    var customers = customerRepository.findAll(filter);

    assertEquals(List.of(1L), customers.stream().map(Customer::getId).toList());
    assertEquals(1, customerRepository.findAllCount(filter));
  }

  @Test
  public void customer_shouldPaginate() {
    var secondPage = customerRepository.findAll(new CustomerFilter().pageNumber(1).pageSize(3));

    assertEquals(4L, secondPage.getFirst().getId());
  }

  @Test
  public void list_shouldSort() {
    var customers =
        customerRepository.findAll(
            new CustomerFilter()
                .sortBy("birthday")
                .sortDirection(CustomerFilter.SortDirectionEnum.DESC));
    assertEquals(List.of(3L, 2L, 1L, 4L), customers.stream().map(Customer::getId).toList());

    var documents =
        documentRepository.findAll(CUSTOMER_ID, new DocumentFilter().sortBy("documentNumber"));
    assertEquals(List.of(5L, 7L, 6L), documents.stream().map(Document::getId).toList());

    var emails = emailRepository.findAll(CUSTOMER_ID, new EmailFilter().sortBy("email"));
    assertEquals(List.of(5L, 6L), emails.stream().map(Email::getId).toList());

    var addresses = addressRepository.findAll(1L, new AddressFilter().sortBy("eircode"));
    assertEquals(List.of(1L), addresses.stream().map(Address::getId).toList());
  }

  @Test
  public void list_shouldRejectUnknownSortField() {
    var filter = new CustomerFilter().sortBy("id; DROP TABLE customer");
    assertThrows(IllegalArgumentException.class, () -> customerRepository.findAll(filter));
  }

  @Test
  public void address_shouldInsertUpdateAndDelete() {
    var address =
        Address.builder()
            .customerId(CUSTOMER_ID)
            .street("Coosan Road")
            .complement("Apt. 104")
            .eircode("N46RP87")
            .city("Athlone")
            .county("Co. Westmeath")
            .country("Ireland")
            .build();
    var id = addressRepository.insert(address).getId();
    assertEquals(address, addressRepository.findByCustomerIdAndId(CUSTOMER_ID, id));

    address.setCity("Moate");
    addressRepository.update(address);
    assertEquals("Moate", addressRepository.findByCustomerIdAndId(CUSTOMER_ID, id).getCity());

    addressRepository.delete(id);
    assertThrows(
        DataNotFoundException.class,
        () -> addressRepository.findByCustomerIdAndId(CUSTOMER_ID, id));

    addressRepository.deleteByCustomerId(CUSTOMER_ID);
    assertTrue(addressRepository.findAllByCustomerId(CUSTOMER_ID).isEmpty());
  }

  @Test
  public void address_shouldApplyEachFilter() {
    for (var filter :
        List.of(
            new AddressFilter().street("Launderette"),
            new AddressFilter().city("Moate"),
            new AddressFilter().county("Westmeath"),
            new AddressFilter().country("Ireland"),
            new AddressFilter().eircode("N33"))) {
      assertEquals(3L, addressRepository.findAll(CUSTOMER_ID, filter).getFirst().getId());
      assertEquals(1, addressRepository.findAllCount(CUSTOMER_ID, filter));
    }
    for (var filter :
        List.of(
            new AddressFilter().street("none"),
            new AddressFilter().city("none"),
            new AddressFilter().county("none"),
            new AddressFilter().country("none"),
            new AddressFilter().eircode("none"))) {
      assertEquals(0, addressRepository.findAllCount(CUSTOMER_ID, filter));
    }
  }

  @Test
  public void email_shouldInsertUpdateAndDelete() {
    var email =
        Email.builder()
            .customerId(CUSTOMER_ID)
            .type(EmailTypeEnum.WORK)
            .email("ryan@tesco.ie")
            .build();
    var id = emailRepository.insert(email).getId();
    assertEquals(email, emailRepository.findByCustomerIdAndId(CUSTOMER_ID, id));

    email.setType(EmailTypeEnum.PERSONAL);
    emailRepository.update(email);
    assertEquals(email, emailRepository.findByCustomerIdAndId(CUSTOMER_ID, id));

    emailRepository.delete(id);
    assertThrows(
        DataNotFoundException.class, () -> emailRepository.findByCustomerIdAndId(CUSTOMER_ID, id));

    emailRepository.deleteByCustomerId(CUSTOMER_ID);
    assertTrue(emailRepository.findAllByCustomerId(CUSTOMER_ID).isEmpty());
  }

  @Test
  public void email_shouldFilterByTypeAndEmail() {
    var filter = new EmailFilter().type(EmailFilter.TypeEnum.PERSONAL).email("yahoo");

    assertEquals(6L, emailRepository.findAll(CUSTOMER_ID, filter).getFirst().getId());
    assertEquals(1, emailRepository.findAllCount(CUSTOMER_ID, filter));
    assertEquals(0, emailRepository.findAllCount(CUSTOMER_ID, filter.email("tesco")));
  }

  @Test
  public void document_shouldInsertUpdateAndDelete() {
    var document =
        Document.builder()
            .customerId(CUSTOMER_ID)
            .type(DocumentTypeEnum.PPS)
            .documentNumber("187263IN")
            .build();
    var id = documentRepository.insert(document).getId();
    assertEquals(document, documentRepository.findByCustomerIdAndId(CUSTOMER_ID, id));

    document.setDocumentNumber("999999IN");
    documentRepository.update(document);
    assertEquals(document, documentRepository.findByCustomerIdAndId(CUSTOMER_ID, id));

    documentRepository.delete(id);
    assertThrows(
        DataNotFoundException.class,
        () -> documentRepository.findByCustomerIdAndId(CUSTOMER_ID, id));

    documentRepository.deleteByCustomerId(CUSTOMER_ID);
    assertTrue(documentRepository.findAllByCustomerId(CUSTOMER_ID).isEmpty());
  }

  @Test
  public void document_shouldFilterByTypeAndNumber() {
    var filter = new DocumentFilter().type(DocumentFilter.TypeEnum.PASSPORT).documentNumber("KL87");

    assertEquals(6L, documentRepository.findAll(CUSTOMER_ID, filter).getFirst().getId());
    assertEquals(1, documentRepository.findAllCount(CUSTOMER_ID, filter));
    assertEquals(0, documentRepository.findAllCount(CUSTOMER_ID, filter.documentNumber("none")));
  }
}
