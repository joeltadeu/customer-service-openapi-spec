package br.com.customer.util;

import net.datafaker.Faker;

public class RandomData {
    private static final Faker faker = new Faker();

    public static String randomFirstName() {
        return faker.name().firstName();
    }

    public static String randomLastName() {
        return faker.name().lastName();
    }
}
