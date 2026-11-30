<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <title><c:out value="${event.title}" /> — Organizer Studio</title>
    <%@ include file="/WEB-INF/views/fragments/head.jspf" %>
</head>
<body class="es-body">

    <%@ include file="/WEB-INF/views/fragments/navbar.jspf" %>

    <main id="main-content" class="container py-5">
        <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-4">
            <a href="${pageContext.request.contextPath}/organizer/dashboard" class="es-btn es-btn-glass es-btn-sm">
                <i class="bi bi-arrow-left"></i> Back to Organizer Studio
            </a>
            <span class="es-mono small" style="color: var(--es-text-muted);">Event #${event.id}</span>
        </div>

        <!-- Flash Alerts -->
        <c:if test="${not empty sessionScope.successMessage}">
            <div class="alert alert-success alert-dismissible fade show border-0 mb-4" style="background: rgba(16,185,129,0.16); color: #a7f3d0;" role="alert">
                <i class="bi bi-check-circle-fill me-2"></i><c:out value="${sessionScope.successMessage}" />
                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
            </div>
            <% session.removeAttribute("successMessage"); %>
        </c:if>

        <c:if test="${not empty sessionScope.errorMessage}">
            <div class="alert alert-danger alert-dismissible fade show border-0 mb-4" style="background: rgba(239,68,68,0.16); color: #fecaca;" role="alert">
                <i class="bi bi-exclamation-triangle-fill me-2"></i><c:out value="${sessionScope.errorMessage}" />
                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
            </div>
            <% session.removeAttribute("errorMessage"); %>
        </c:if>

        <!-- Event Overview Header -->
        <div class="es-panel-glass p-4 p-md-5 mb-4">
            <div class="d-flex flex-wrap justify-content-between align-items-start gap-3">
                <div>
                    <div class="d-flex align-items-center gap-2 mb-2">
                        <c:choose>
                            <c:when test="${event.status == 'APPROVED'}"><span class="es-status es-status--approved">APPROVED &bull; LIVE</span></c:when>
                            <c:when test="${event.status == 'PENDING'}"><span class="es-status es-status--pending">PENDING REVIEW</span></c:when>
                            <c:when test="${event.status == 'REJECTED'}"><span class="es-status es-status--rejected">REVISION REQUIRED</span></c:when>
                            <c:otherwise><span class="es-status es-status--info">${event.status}</span></c:otherwise>
                        </c:choose>
                        <span class="es-status es-status--info">${confirmedAttendees} Confirmed</span>
                    </div>
                    <h1 class="es-display fw-bold h2 text-white mb-2"><c:out value="${event.title}" /></h1>
                    <div class="d-flex flex-wrap gap-4 small" style="color: var(--es-text-soft);">
                        <span><i class="bi bi-calendar3 me-1" style="color: #c084fc;"></i><c:out value="${event.date}" /></span>
                        <span><i class="bi bi-clock me-1" style="color: #c084fc;"></i><c:out value="${event.time}" /></span>
                        <span><i class="bi bi-geo-alt-fill me-1" style="color: #c084fc;"></i><c:out value="${event.venue}" /></span>
                    </div>
                </div>

                <div class="d-flex flex-wrap gap-2">
                    <button type="button" class="es-btn es-btn-glass es-btn-sm" data-bs-toggle="modal" data-bs-target="#editEventModal">
                        <i class="bi bi-pencil-square"></i> Edit Event
                    </button>
                    <c:if test="${event.status == 'REJECTED'}">
                        <form action="${pageContext.request.contextPath}/organizer/events" method="post" class="d-inline">
                            <input type="hidden" name="action" value="submit">
                            <input type="hidden" name="id" value="${event.id}">
                            <button type="submit" class="es-btn es-btn-primary es-btn-sm">
                                <i class="bi bi-arrow-repeat"></i> Resubmit for Approval
                            </button>
                        </form>
                    </c:if>
                </div>
            </div>

            <c:if test="${not empty event.description}">
                <p class="mt-3 pt-3 mb-0 small border-top" style="border-color: rgba(255,255,255,0.08) !important; color: var(--es-text-muted); white-space: pre-line;">
                    <c:out value="${event.description}" />
                </p>
            </c:if>
        </div>

        <!-- Ticket Tiers Section -->
        <div class="es-panel p-4 mb-4">
            <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3">
                <div>
                    <h5 class="es-display fw-bold text-white mb-0">
                        <i class="bi bi-tags-fill me-2" style="color: var(--es-magenta);"></i>Ticket Tiers &amp; Pricing (${tickets.size()})
                    </h5>
                </div>
                <button type="button" class="es-btn es-btn-primary es-btn-sm" data-bs-toggle="modal" data-bs-target="#addTicketModal">
                    <i class="bi bi-plus-circle"></i> Add Ticket Tier
                </button>
            </div>

            <c:choose>
                <c:when test="${empty tickets}">
                    <div class="p-4 text-center small" style="color: var(--es-text-muted);">
                        No ticket tiers configured yet. Add a tier to enable attendee bookings.
                    </div>
                </c:when>
                <c:otherwise>
                    <div class="table-responsive es-table-wrap">
                        <table class="table table-hover align-middle mb-0 small">
                            <thead>
                                <tr>
                                    <th>Tier Name</th>
                                    <th>Price</th>
                                    <th>Total Quota</th>
                                    <th>Available</th>
                                    <th>Sold</th>
                                    <th>Status</th>
                                    <th class="text-end">Actions</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:forEach var="tk" items="${tickets}">
                                    <c:set var="soldCount" value="${tk.quantity - tk.availableQuantity}" />
                                    <tr>
                                        <td class="fw-bold text-white"><c:out value="${tk.ticketType}" /></td>
                                        <td class="es-mono">
                                            <c:choose>
                                                <c:when test="${tk.price == 0}"><span class="es-status es-status--approved">FREE</span></c:when>
                                                <c:otherwise>₹${tk.price}</c:otherwise>
                                            </c:choose>
                                        </td>
                                        <td class="es-mono">${tk.quantity} seats</td>
                                        <td class="es-mono" style="color: #c084fc;">${tk.availableQuantity}</td>
                                        <td class="es-mono">${soldCount}</td>
                                        <td>
                                            <c:choose>
                                                <c:when test="${tk.isSoldOut()}"><span class="es-status es-status--rejected">SOLD OUT</span></c:when>
                                                <c:otherwise><span class="es-status es-status--approved">AVAILABLE</span></c:otherwise>
                                            </c:choose>
                                        </td>
                                        <td class="text-end">
                                            <div class="d-inline-flex gap-2">
                                                <button type="button" class="es-btn es-btn-glass es-btn-sm"
                                                        onclick="populateEditTicketModal('${tk.id}', '<c:out value="${tk.ticketType}" />', '${tk.price}', '${tk.quantity}', '${soldCount}')"
                                                        data-bs-toggle="modal" data-bs-target="#editTicketModal">
                                                    <i class="bi bi-pencil"></i> Edit
                                                </button>
                                                <button type="button" class="es-btn es-btn-danger-glass es-btn-sm"
                                                        onclick="populateDeleteTicketModal('${tk.id}', '<c:out value="${tk.ticketType}" />')"
                                                        data-bs-toggle="modal" data-bs-target="#deleteTicketModal"
                                                        <c:if test="${soldCount > 0}">disabled title="Cannot delete tier with sold tickets"</c:if>>
                                                    <i class="bi bi-trash"></i>
                                                </button>
                                            </div>
                                        </td>
                                    </tr>
                                </c:forEach>
                            </tbody>
                        </table>
                    </div>
                </c:otherwise>
            </c:choose>
        </div>

        <!-- Registered Attendees Roster -->
        <div class="es-panel p-4">
            <div class="d-flex justify-content-between align-items-center mb-3">
                <div>
                    <h5 class="es-display fw-bold text-white mb-0">
                        <i class="bi bi-people-fill me-2" style="color: #c084fc;"></i>Registered Attendees Roster (${registrations.size()})
                    </h5>
                </div>
            </div>

            <c:choose>
                <c:when test="${empty registrations}">
                    <div class="p-4 text-center small" style="color: var(--es-text-muted);">
                        No attendees have registered for this event yet.
                    </div>
                </c:when>
                <c:otherwise>
                    <div class="table-responsive es-table-wrap">
                        <table class="table table-hover align-middle mb-0 small">
                            <thead>
                                <tr>
                                    <th>ID</th>
                                    <th>Attendee Name</th>
                                    <th>Email</th>
                                    <th>Ticket Tier</th>
                                    <th>Date</th>
                                    <th class="text-end">Status</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:forEach var="rg" items="${registrations}">
                                    <tr>
                                        <td class="es-mono">#${rg.id}</td>
                                        <td class="fw-bold text-white"><c:out value="${rg.attendeeName}" /></td>
                                        <td><c:out value="${rg.attendeeEmail}" /></td>
                                        <td><span class="es-status es-status--info"><c:out value="${rg.ticketType}" /></span></td>
                                        <td class="es-mono"><c:out value="${rg.registrationDate}" /></td>
                                        <td class="text-end">
                                            <c:choose>
                                                <c:when test="${rg.status == 'CONFIRMED'}"><span class="es-status es-status--approved">CONFIRMED</span></c:when>
                                                <c:when test="${rg.status == 'CANCELLED'}"><span class="es-status es-status--rejected">CANCELLED</span></c:when>
                                                <c:otherwise><span class="es-status es-status--info">${rg.status}</span></c:otherwise>
                                            </c:choose>
                                        </td>
                                    </tr>
                                </c:forEach>
                            </tbody>
                        </table>
                    </div>
                </c:otherwise>
            </c:choose>
        </div>
    </main>

    <!-- Modal: Edit Event -->
    <div class="modal fade" id="editEventModal" tabindex="-1" aria-labelledby="editEventModalLabel" aria-hidden="true">
        <div class="modal-dialog modal-lg modal-dialog-centered">
            <div class="modal-content">
                <form action="${pageContext.request.contextPath}/organizer/events" method="post">
                    <input type="hidden" name="action" value="edit">
                    <input type="hidden" name="id" value="${event.id}">
                    <div class="modal-header">
                        <h5 class="modal-title es-display fw-bold text-white" id="editEventModalLabel">Edit Event Details</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                    </div>
                    <div class="modal-body">
                        <div class="mb-3">
                            <label for="editTitle" class="form-label small fw-semibold">Title</label>
                            <input type="text" class="form-control" id="editTitle" name="title" value="<c:out value='${event.title}' />" required>
                        </div>
                        <div class="row g-3 mb-3">
                            <div class="col-md-6">
                                <label for="editDate" class="form-label small fw-semibold">Date</label>
                                <input type="date" class="form-control" id="editDate" name="date" value="${event.date}" required>
                            </div>
                            <div class="col-md-6">
                                <label for="editTime" class="form-label small fw-semibold">Time</label>
                                <input type="time" class="form-control" id="editTime" name="time" value="${event.time}" required>
                            </div>
                        </div>
                        <div class="mb-3">
                            <label for="editVenue" class="form-label small fw-semibold">Venue</label>
                            <input type="text" class="form-control" id="editVenue" name="venue" value="<c:out value='${event.venue}' />" required>
                        </div>
                        <div class="mb-0">
                            <label for="editDescription" class="form-label small fw-semibold">Description</label>
                            <textarea class="form-control" id="editDescription" name="description" rows="4"><c:out value="${event.description}" /></textarea>
                        </div>
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="es-btn es-btn-glass es-btn-sm" data-bs-dismiss="modal">Cancel</button>
                        <button type="submit" class="es-btn es-btn-primary es-btn-sm">Save Changes</button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <!-- Modal: Add Ticket Tier -->
    <div class="modal fade" id="addTicketModal" tabindex="-1" aria-labelledby="addTicketModalLabel" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content">
                <form action="${pageContext.request.contextPath}/organizer/events" method="post">
                    <input type="hidden" name="action" value="add_ticket">
                    <input type="hidden" name="eventId" value="${event.id}">
                    <div class="modal-header">
                        <h5 class="modal-title es-display fw-bold text-white" id="addTicketModalLabel">Add Ticket Tier</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                    </div>
                    <div class="modal-body">
                        <div class="mb-3">
                            <label for="addTicketType" class="form-label small fw-semibold">Tier Name</label>
                            <input type="text" class="form-control" id="addTicketType" name="ticketType" placeholder="e.g. VIP All-Access, General Admission" required>
                        </div>
                        <div class="row g-3">
                            <div class="col-md-6">
                                <label for="addPrice" class="form-label small fw-semibold">Price (₹ INR)</label>
                                <input type="number" step="0.01" min="0" class="form-control" id="addPrice" name="price" value="0.00" required>
                            </div>
                            <div class="col-md-6">
                                <label for="addQuantity" class="form-label small fw-semibold">Seat Quota</label>
                                <input type="number" min="1" class="form-control" id="addQuantity" name="quantity" value="50" required>
                            </div>
                        </div>
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="es-btn es-btn-glass es-btn-sm" data-bs-dismiss="modal">Cancel</button>
                        <button type="submit" class="es-btn es-btn-primary es-btn-sm">Add Tier</button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <!-- Modal: Edit Ticket Tier -->
    <div class="modal fade" id="editTicketModal" tabindex="-1" aria-labelledby="editTicketModalLabel" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content">
                <form action="${pageContext.request.contextPath}/organizer/events" method="post">
                    <input type="hidden" name="action" value="edit_ticket">
                    <input type="hidden" name="eventId" value="${event.id}">
                    <input type="hidden" id="editTicketId" name="ticketId" value="">
                    <div class="modal-header">
                        <h5 class="modal-title es-display fw-bold text-white" id="editTicketModalLabel">Edit Ticket Tier</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                    </div>
                    <div class="modal-body">
                        <div class="mb-3">
                            <label for="editTicketType" class="form-label small fw-semibold">Tier Name</label>
                            <input type="text" class="form-control" id="editTicketType" name="ticketType" required>
                        </div>
                        <div class="row g-3">
                            <div class="col-md-6">
                                <label for="editPrice" class="form-label small fw-semibold">Price (₹ INR)</label>
                                <input type="number" step="0.01" min="0" class="form-control" id="editPrice" name="price" required>
                            </div>
                            <div class="col-md-6">
                                <label for="editQuantity" class="form-label small fw-semibold">Seat Quota</label>
                                <input type="number" min="1" class="form-control" id="editQuantity" name="quantity" required>
                                <div id="editSoldNote" class="form-text small" style="color: var(--es-text-muted);"></div>
                            </div>
                        </div>
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="es-btn es-btn-glass es-btn-sm" data-bs-dismiss="modal">Cancel</button>
                        <button type="submit" class="es-btn es-btn-primary es-btn-sm">Save Changes</button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <!-- Modal: Delete Ticket Tier -->
    <div class="modal fade" id="deleteTicketModal" tabindex="-1" aria-labelledby="deleteTicketModalLabel" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content">
                <form action="${pageContext.request.contextPath}/organizer/events" method="post">
                    <input type="hidden" name="action" value="delete_ticket">
                    <input type="hidden" name="eventId" value="${event.id}">
                    <input type="hidden" id="deleteTicketId" name="ticketId" value="">
                    <div class="modal-header">
                        <h5 class="modal-title es-display fw-bold text-danger" id="deleteTicketModalLabel">Delete Ticket Tier</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                    </div>
                    <div class="modal-body">
                        <p class="mb-1">Are you sure you want to delete <strong id="deleteTicketTypeName"></strong>?</p>
                        <p class="small mb-0" style="color: var(--es-text-muted);">Tiers with already sold tickets cannot be deleted.</p>
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="es-btn es-btn-glass es-btn-sm" data-bs-dismiss="modal">Cancel</button>
                        <button type="submit" class="es-btn es-btn-danger-glass es-btn-sm">Delete Tier</button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <%@ include file="/WEB-INF/views/fragments/footer.jspf" %>
    <script>
        function populateEditTicketModal(ticketId, type, price, quantity, sold) {
            document.getElementById('editTicketId').value = ticketId;
            document.getElementById('editTicketType').value = type;
            document.getElementById('editPrice').value = price;
            document.getElementById('editQuantity').value = quantity;
            document.getElementById('editQuantity').min = sold;
            document.getElementById('editSoldNote').innerText = 'Minimum quota: ' + sold + ' (already claimed).';
        }
        function populateDeleteTicketModal(ticketId, type) {
            document.getElementById('deleteTicketId').value = ticketId;
            document.getElementById('deleteTicketTypeName').innerText = type;
        }
    </script>
</body>
</html>
