package com.eventsphere.model;

import java.math.BigDecimal;
import java.time.LocalDateTime;

/**
 * Domain entity representing financial transactions and ticket purchase receipts.
 */
public class TicketPurchase extends BaseEntity {

    private static final long serialVersionUID = 1L;

    private Long registrationId;
    private Long attendeeId;
    private BigDecimal amount;
    private PaymentStatus paymentStatus;
    private String paymentMethod;
    private String transactionId;
    private LocalDateTime purchaseDate;

    public TicketPurchase() {
        super();
        this.amount = BigDecimal.ZERO;
        this.paymentStatus = PaymentStatus.COMPLETED;
        this.paymentMethod = "STANDARD";
        this.purchaseDate = LocalDateTime.now();
    }

    public TicketPurchase(Long id, Long registrationId, Long attendeeId, BigDecimal amount,
                          PaymentStatus paymentStatus, String paymentMethod,
                          String transactionId, LocalDateTime purchaseDate) {
        super(id);
        this.registrationId = registrationId;
        this.attendeeId = attendeeId;
        this.amount = amount;
        this.paymentStatus = paymentStatus;
        this.paymentMethod = paymentMethod;
        this.transactionId = transactionId;
        this.purchaseDate = purchaseDate;
    }

    public Long getRegistrationId() {
        return registrationId;
    }

    public void setRegistrationId(Long registrationId) {
        this.registrationId = registrationId;
    }

    public Long getAttendeeId() {
        return attendeeId;
    }

    public void setAttendeeId(Long attendeeId) {
        this.attendeeId = attendeeId;
    }

    public BigDecimal getAmount() {
        return amount;
    }

    public void setAmount(BigDecimal amount) {
        this.amount = amount;
    }

    public PaymentStatus getPaymentStatus() {
        return paymentStatus;
    }

    public void setPaymentStatus(PaymentStatus paymentStatus) {
        this.paymentStatus = paymentStatus;
    }

    public String getPaymentMethod() {
        return paymentMethod;
    }

    public void setPaymentMethod(String paymentMethod) {
        this.paymentMethod = paymentMethod;
    }

    public String getTransactionId() {
        return transactionId;
    }

    public void setTransactionId(String transactionId) {
        this.transactionId = transactionId;
    }

    public LocalDateTime getPurchaseDate() {
        return purchaseDate;
    }

    public void setPurchaseDate(LocalDateTime purchaseDate) {
        this.purchaseDate = purchaseDate;
    }

    @Override
    public String toString() {
        return "TicketPurchase{" +
                "id=" + getId() +
                ", registrationId=" + registrationId +
                ", attendeeId=" + attendeeId +
                ", amount=" + amount +
                ", paymentStatus=" + paymentStatus +
                ", transactionId='" + transactionId + '\'' +
                ", purchaseDate=" + purchaseDate +
                '}';
    }
}
