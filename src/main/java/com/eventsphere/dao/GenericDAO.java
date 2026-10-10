package com.eventsphere.dao;

import java.util.List;
import java.util.Optional;

/**
 * Generic Data Access Object contract demonstrating generic abstraction and polymorphic persistence operations.
 *
 * @param <T>  Domain entity type
 * @param <ID> Primary key identity type
 */
public interface GenericDAO<T, ID> {

    /**
     * Retrieves an entity by its unique primary key.
     *
     * @param id primary key identifier
     * @return Optional containing the entity if found, empty otherwise
     */
    Optional<T> findById(ID id);

    /**
     * Retrieves all entities belonging to this type.
     *
     * @return list of entities
     */
    List<T> findAll();

    /**
     * Persists a new entity into the database.
     *
     * @param entity the entity to create
     * @return the persisted entity with generated primary key
     */
    T save(T entity);

    /**
     * Updates an existing entity in the database.
     *
     * @param entity the entity with modified fields
     * @return true if updated successfully, false otherwise
     */
    boolean update(T entity);

    /**
     * Removes an entity by its primary key identifier.
     *
     * @param id primary key identifier
     * @return true if deleted successfully, false otherwise
     */
    boolean deleteById(ID id);
}
