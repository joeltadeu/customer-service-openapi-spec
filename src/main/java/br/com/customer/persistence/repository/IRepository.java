package br.com.customer.persistence.repository;

import java.util.Map;

public interface IRepository {
  public String STRING_SEARCH_PATTERN = "%%%s%%";
  default void addPagination(StringBuilder query, Integer pageSize, Long pageOffset) {
    if (pageSize != null) query.append(" LIMIT ").append(pageSize);
    if (pageOffset != null) query.append(" OFFSET ").append(pageOffset);
  }

  /** Only the names in {@code columns} reach the SQL. The id keeps the order of the pages stable. */
  default void addSorting(
      StringBuilder query, Map<String, String> columns, String sortBy, Enum<?> sortDirection) {
    var column = columns.get(sortBy == null ? "id" : sortBy);
    if (column == null)
      throw new IllegalArgumentException(
          "sortBy must be one of " + columns.keySet().stream().sorted().toList());
    var direction = sortDirection == null ? "ASC" : sortDirection.name();
    query.append(" ORDER BY ").append(column).append(' ').append(direction);
    if (!column.equals(columns.get("id")))
      query.append(", ").append(columns.get("id")).append(' ').append(direction);
  }

  default StringBuilder queryBuilder(String sql) {
    return new StringBuilder(sql);
  }

}
