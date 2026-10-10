<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><c:out value="${event.title}" /> - Event Management Studio</title>
    <!-- Bootstrap 5 CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet" integrity="sha384-QWTKZyjpPEjISv5WaRU9OFeRpok6YctnYmDr5pNlyT2bRjXh0JMhjY6hW+ALEwIH" crossorigin="anonymous">
    <!-- Bootstrap Icons -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    <!-- Custom CSS -->
    <link href="${pageContext.request.contextPath}/assets/css/style.css" rel="stylesheet">
</head>
<body class="bg-light">

    <!-- Top Navigation -->
    <nav class="navbar navbar-expand-lg navbar-custom">
        <div class="container">
            <a class="navbar-brand-logo" href="${pageContext.request.contextPath}/organizer/dashboard">
                <i class="bi bi-megaphone-fill text-primary"></i>
                <span>Event<b>Sphere</b> <small class="badge bg-primary-subtle text-primary ms-1 fs-6">Organizer</small></span>
            </a>
            <div class="d-flex align-items-center gap-3">
                <div class="d-none d-md-block text-end">
                    <div class="fw-semibold text-dark small"><c:out value="${sessionScope.user.name}" /></div>
                    <div class="text-muted" style="font-size: 0.75rem;"><c:out value="${sessionScope.user.email}" /></div>
                </div>
                <a href="${pageContext.request.contextPath}/logout" class="btn btn-outline-danger btn-sm">
                    <i class="bi bi-box-arrow-right me-1"></i> Sign Out
                </a>
            </div>
        </div>
    </nav>

    <!-- Sub Navigation / Breadcrumb -->
    <div class="bg-white border-bottom shadow-sm mb-4">
        <div class="container py-2 d-flex justify-content-between align-items-center">
            <nav aria-label="breadcrumb">
                <ol class="breadcrumb mb-0 small">
                    <li class="breadcrumb-item"><a href="${pageContext.request.contextPath}/organizer/dashboard" class="text-decoration-none">Organizer Studio</a></li>
                    <li class="breadcrumb-item active" aria-current="page"><c:out value="${event.title}" /></li>
                </ol>
            </nav>
            <a href="${pageContext.request.contextPath}/organizer/dashboard" class="btn btn-outline-secondary btn-sm">
                <i class="bi bi-arrow-left me-1"></i> Back to Dashboard
            </a>
        </div>
    </div>

    <!-- Main Content Container -->
    <main class="container mb-5">

        <!-- Flash Alerts -->
        <c:if test="${not empty sessionScope.successMessage}">
            <div class="alert alert-success alert-dismissible fade show shadow-sm" role="alert">
                <i class="bi bi-check-circle-fill me-2"></i> <c:out value="${sessionScope.successMessage}" />
                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
            </div>
            <% session.removeAttribute("successMessage"); %>
        </c:if>

        <c:if test="${not empty sessionScope.errorMessage}">
            <div class="alert alert-danger alert-dismissible fade show shadow-sm" role="alert">
                <i class="bi bi-exclamation-triangle-fill me-2"></i> <c:out value="${sessionScope.errorMessage}" />
                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
            </div>
            <% session.removeAttribute("errorMessage"); %>
        </c:if>

        <!-- Event Overview Header Card -->
        <div class="card border-0 shadow-sm rounded-4 mb-4">
            <div class="card-body p-4">
                <div class="d-flex flex-wrap justify-content-between align-items-start gap-3">
                    <div>
                        <div class="d-flex align-items-center gap-2 mb-2">
                            <span class="badge bg-light text-muted border">Event #${event.id}</span>
                            <c:choose>
                                <c:when test="${event.status == 'APPROVED'}">
                                    <span class="badge badge-status badge-approved fs-6">APPROVED &bull; LIVE</span>
                                </c:when>
                                <c:when test="${event.status == 'PENDING'}">
                                    <span class="badge badge-status badge-pending fs-6">PENDING REVIEW</span>
                                </c:when>
                                <c:when test="${event.status == 'REJECTED'}">
                                    <span class="badge badge-status badge-rejected fs-6">REVISION REQUIRED</span>
                                </c:when>
                                <c:otherwise>
                                    <span class="badge bg-secondary-subtle text-secondary fs-6">${event.status}</span>
                                </c:otherwise>
                            </c:choose>
                        </div>
                        <h2 class="fw-bold text-dark mb-2"><c:out value="${event.title}" /></h2>
                        <div class="d-flex flex-wrap gap-4 text-secondary small">
                            <span><i class="bi bi-calendar3 me-1 text-primary"></i> <b>Date:</b> <c:out value="${event.date}" /></span>
                            <span><i class="bi bi-clock me-1 text-primary"></i> <b>Time:</b> <c:out value="${event.time}" /></span>
                            <span><i class="bi bi-geo-alt-fill me-1 text-primary"></i> <b>Venue:</b> <c:out value="${event.venue}" /></span>
                        </div>
                    </div>
                    <div class="d-flex flex-wrap gap-2">
                        <button type="button" class="btn btn-outline-primary btn-sm px-3" data-bs-toggle="modal" data-bs-target="#editEventModal">
                            <i class="bi bi-pencil-square me-1"></i> Edit Event
                        </button>
                        <c:if test="${event.status == 'REJECTED'}">
                            <form action="${pageContext.request.contextPath}/organizer/events" method="post" class="d-inline">
                                <input type="hidden" name="action" value="submit">
                                <input type="hidden" name="id" value="${event.id}">
                                <button type="submit" class="btn btn-warning btn-sm px-3 shadow-sm text-dark fw-semibold">
                                    <i class="bi bi-arrow-repeat me-1"></i> Resubmit for Approval
                                </button>
                            </form>
                        </c:if>
                    </div>
                </div>

                <hr class="my-4 text-muted opacity-25">

                <!-- Workflow Status Banner -->
                <c:choose>
                    <c:when test="${event.status == 'APPROVED'}">
                        <div class="p-3 bg-success bg-opacity-10 border border-success border-opacity-25 rounded-3 mb-4 d-flex align-items-center gap-3">
                            <i class="bi bi-check-circle-fill text-success fs-3"></i>
                            <div>
                                <div class="fw-bold text-success">Verified &amp; Publicly Published</div>
                                <div class="text-secondary small">This event has been approved by the Administrator and is active in the public EventSphere catalog. Attendees can view details and register for tickets.</div>
                            </div>
                        </div>
                    </c:when>
                    <c:when test="${event.status == 'PENDING'}">
                        <div class="p-3 bg-warning bg-opacity-10 border border-warning border-opacity-25 rounded-3 mb-4 d-flex align-items-center gap-3">
                            <i class="bi bi-hourglass-split text-warning fs-3"></i>
                            <div>
                                <div class="fw-bold text-dark">Awaiting Administrator Review</div>
                                <div class="text-secondary small">Your event is in the administrative verification queue. Only Administrators can approve or reject event submissions. You will be notified once reviewed.</div>
                            </div>
                        </div>
                    </c:when>
                    <c:when test="${event.status == 'REJECTED'}">
                        <div class="p-3 bg-danger bg-opacity-10 border border-danger border-opacity-25 rounded-3 mb-4 d-flex align-items-center gap-3">
                            <i class="bi bi-exclamation-octagon-fill text-danger fs-3"></i>
                            <div>
                                <div class="fw-bold text-danger">Changes Requested / Rejected</div>
                                <div class="text-secondary small">An Administrator reviewed this event and did not approve it. Please edit the details or scheduling using the "Edit Event" action above, then resubmit for review.</div>
                            </div>
                        </div>
                    </c:when>
                </c:choose>

                <!-- Detailed Info Grid -->
                <div class="row g-4">
                    <div class="col-lg-8">
                        <h6 class="fw-bold text-dark mb-2"><i class="bi bi-card-text me-2 text-primary"></i>Event Description</h6>
                        <div class="p-3 bg-light rounded-3 text-secondary small" style="white-space: pre-line;">
                            <c:out value="${event.description != null && not empty event.description ? event.description : 'No description provided.'}" />
                        </div>
                    </div>
                    <div class="col-lg-4">
                        <h6 class="fw-bold text-dark mb-2"><i class="bi bi-person-badge-fill me-2 text-primary"></i>Organizer Information</h6>
                        <div class="p-3 bg-light rounded-3 small">
                            <div class="d-flex justify-content-between py-1 border-bottom">
                                <span class="text-muted">Lead Organizer:</span>
                                <span class="fw-semibold text-dark"><c:out value="${event.organizerName != null ? event.organizerName : sessionScope.user.name}" /></span>
                            </div>
                            <div class="d-flex justify-content-between py-1 border-bottom">
                                <span class="text-muted">Contact Email:</span>
                                <span class="text-dark"><c:out value="${event.organizerEmail != null ? event.organizerEmail : sessionScope.user.email}" /></span>
                            </div>
                            <div class="d-flex justify-content-between py-1">
                                <span class="text-muted">Organizer ID:</span>
                                <span class="text-secondary">#<c:out value="${event.organizerId}" /></span>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <!-- Metric KPI Cards for this Event -->
        <div class="row g-3 mb-4">
            <div class="col-sm-6 col-lg-3">
                <div class="card border-0 shadow-sm rounded-3 p-3 bg-white">
                    <div class="text-muted small fw-semibold text-uppercase">Confirmed Attendees</div>
                    <div class="fs-3 fw-bold text-success mt-1">${confirmedAttendees}</div>
                    <div class="text-muted small">Registered ticket holders</div>
                </div>
            </div>
            <div class="col-sm-6 col-lg-3">
                <div class="card border-0 shadow-sm rounded-3 p-3 bg-white">
                    <div class="text-muted small fw-semibold text-uppercase">Configured Tiers</div>
                    <div class="fs-3 fw-bold text-primary mt-1">${tickets.size()}</div>
                    <div class="text-muted small">Active ticket classes</div>
                </div>
            </div>
            <div class="col-sm-6 col-lg-3">
                <div class="card border-0 shadow-sm rounded-3 p-3 bg-white">
                    <div class="text-muted small fw-semibold text-uppercase">Total Registrations</div>
                    <div class="fs-3 fw-bold text-info mt-1">${registrations.size()}</div>
                    <div class="text-muted small">All registration records</div>
                </div>
            </div>
            <div class="col-sm-6 col-lg-3">
                <div class="card border-0 shadow-sm rounded-3 p-3 bg-white">
                    <div class="text-muted small fw-semibold text-uppercase">Governance Status</div>
                    <div class="fs-4 fw-bold mt-1 text-dark">${event.status}</div>
                    <div class="text-muted small">Admin workflow status</div>
                </div>
            </div>
        </div>

        <!-- Section: Ticket Tiers & Pricing Management -->
        <div class="card border-0 shadow-sm rounded-4 mb-4">
            <div class="card-header bg-white py-3 border-0 d-flex justify-content-between align-items-center">
                <div>
                    <h6 class="fw-bold mb-0 text-dark"><i class="bi bi-tags-fill me-2 text-success"></i>Ticket Tiers &amp; Quota Management</h6>
                    <small class="text-muted">Configure access tiers, tier pricing, and seat quotas for this event.</small>
                </div>
                <button type="button" class="btn btn-sm btn-success px-3" data-bs-toggle="modal" data-bs-target="#addTicketModal">
                    <i class="bi bi-plus-circle me-1"></i> Add Ticket Tier
                </button>
            </div>
            <div class="card-body p-0">
                <c:choose>
                    <c:when test="${empty tickets}">
                        <div class="p-5 text-center text-muted">
                            <i class="bi bi-ticket-perforated fs-1 opacity-50 d-block mb-3"></i>
                            <h6>No ticket tiers configured for this event.</h6>
                            <p class="small mb-3">Add at least one ticket tier (e.g. Free, Standard, VIP) so attendees can register.</p>
                            <button type="button" class="btn btn-sm btn-success" data-bs-toggle="modal" data-bs-target="#addTicketModal">
                                <i class="bi bi-plus-circle me-1"></i> Add First Ticket Tier
                            </button>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <div class="table-responsive">
                            <table class="table table-hover align-middle mb-0 small">
                                <thead class="table-light">
                                    <tr>
                                        <th class="ps-4">Tier Name</th>
                                        <th>Price</th>
                                        <th>Total Quota</th>
                                        <th>Available</th>
                                        <th>Claimed / Sold</th>
                                        <th>Inventory Status</th>
                                        <th class="text-end pe-4">Actions</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <c:forEach var="tk" items="${tickets}">
                                        <c:set var="soldCount" value="${tk.quantity - tk.availableQuantity}" />
                                        <tr>
                                            <td class="ps-4 fw-semibold text-dark"><c:out value="${tk.ticketType}" /></td>
                                            <td>
                                                <c:choose>
                                                    <c:when test="${tk.price == 0}">
                                                        <span class="badge bg-success-subtle text-success">Free</span>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <span class="fw-bold text-dark">₹${tk.price}</span>
                                                    </c:otherwise>
                                                </c:choose>
                                            </td>
                                            <td>${tk.quantity} seats</td>
                                            <td><span class="fw-semibold text-primary">${tk.availableQuantity}</span></td>
                                            <td><span class="fw-semibold text-secondary">${soldCount}</span></td>
                                            <td>
                                                <c:choose>
                                                    <c:when test="${tk.isSoldOut()}">
                                                        <span class="badge bg-danger-subtle text-danger">SOLD OUT</span>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <span class="badge bg-success-subtle text-success">AVAILABLE</span>
                                                    </c:otherwise>
                                                </c:choose>
                                            </td>
                                            <td class="text-end pe-4">
                                                <div class="btn-group btn-group-sm">
                                                    <button type="button" class="btn btn-outline-secondary"
                                                            onclick="populateEditTicketModal('${tk.id}', '<c:out value="${tk.ticketType}" />', '${tk.price}', '${tk.quantity}', '${soldCount}')"
                                                            data-bs-toggle="modal" data-bs-target="#editTicketModal">
                                                        <i class="bi bi-pencil"></i> Edit
                                                    </button>
                                                    <button type="button" class="btn btn-outline-danger"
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
        </div>

        <!-- Section: Registered & Confirmed Attendees -->
        <div class="card border-0 shadow-sm rounded-4">
            <div class="card-header bg-white py-3 border-0 d-flex justify-content-between align-items-center">
                <div>
                    <h6 class="fw-bold mb-0 text-dark"><i class="bi bi-people-fill me-2 text-primary"></i>Registered Attendees Roster (${registrations.size()})</h6>
                    <small class="text-muted">Participant roster with confirmed reservation records.</small>
                </div>
            </div>
            <div class="card-body p-0">
                <c:choose>
                    <c:when test="${empty registrations}">
                        <div class="p-4 text-center text-muted small">
                            <i class="bi bi-person-x fs-2 opacity-50 d-block mb-2"></i>
                            <span>No attendees have registered for this event yet. Once approved, attendees can book tickets from the catalog.</span>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <div class="table-responsive">
                            <table class="table table-hover align-middle mb-0 small">
                                <thead class="table-light">
                                    <tr>
                                        <th class="ps-4">Registration ID</th>
                                        <th>Attendee Name</th>
                                        <th>Attendee Email</th>
                                        <th>Ticket Tier</th>
                                        <th>Registration Date</th>
                                        <th class="text-end pe-4">Status</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <c:forEach var="rg" items="${registrations}">
                                        <tr>
                                            <td class="ps-4 text-muted fw-semibold">#${rg.id}</td>
                                            <td class="fw-semibold text-dark"><c:out value="${rg.attendeeName}" /></td>
                                            <td class="text-secondary"><c:out value="${rg.attendeeEmail}" /></td>
                                            <td><span class="badge bg-light text-dark border"><c:out value="${rg.ticketType}" /></span></td>
                                            <td class="text-muted"><c:out value="${rg.registrationDate}" /></td>
                                            <td class="text-end pe-4">
                                                <c:choose>
                                                    <c:when test="${rg.status == 'CONFIRMED'}">
                                                        <span class="badge bg-success-subtle text-success">CONFIRMED</span>
                                                    </c:when>
                                                    <c:when test="${rg.status == 'CANCELLED'}">
                                                        <span class="badge bg-danger-subtle text-danger">CANCELLED</span>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <span class="badge bg-secondary-subtle text-secondary">${rg.status}</span>
                                                    </c:otherwise>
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
        </div>

    </main>

    <!-- Modal: Edit Event Details -->
    <div class="modal fade" id="editEventModal" tabindex="-1" aria-labelledby="editEventModalLabel" aria-hidden="true">
        <div class="modal-dialog modal-lg">
            <div class="modal-content rounded-4 border-0 shadow">
                <form action="${pageContext.request.contextPath}/organizer/events" method="post">
                    <input type="hidden" name="action" value="edit">
                    <input type="hidden" name="id" value="${event.id}">
                    <div class="modal-header border-bottom-0 pb-0">
                        <h5 class="modal-title fw-bold" id="editEventModalLabel"><i class="bi bi-pencil-square text-primary me-2"></i>Edit Event Details</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                    </div>
                    <div class="modal-body py-3">
                        <div class="mb-3">
                            <label for="editTitle" class="form-label small fw-semibold">Event Title</label>
                            <input type="text" class="form-control" id="editTitle" name="title" value="<c:out value="${event.title}" />" required>
                        </div>
                        <div class="row g-3 mb-3">
                            <div class="col-md-6">
                                <label for="editDate" class="form-label small fw-semibold">Event Date</label>
                                <input type="date" class="form-control" id="editDate" name="date" value="${event.date}" required>
                            </div>
                            <div class="col-md-6">
                                <label for="editTime" class="form-label small fw-semibold">Event Time</label>
                                <input type="time" class="form-control" id="editTime" name="time" value="${event.time}" required>
                            </div>
                        </div>
                        <div class="mb-3">
                            <label for="editVenue" class="form-label small fw-semibold">Venue / Location</label>
                            <input type="text" class="form-control" id="editVenue" name="venue" value="<c:out value="${event.venue}" />" required>
                        </div>
                        <div class="mb-3">
                            <label for="editDescription" class="form-label small fw-semibold">Event Scope &amp; Description</label>
                            <textarea class="form-control" id="editDescription" name="description" rows="4"><c:out value="${event.description}" /></textarea>
                        </div>
                    </div>
                    <div class="modal-footer border-top-0 pt-0">
                        <button type="button" class="btn btn-light" data-bs-dismiss="modal">Cancel</button>
                        <button type="submit" class="btn btn-primary px-4"><i class="bi bi-save me-1"></i>Save Changes</button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <!-- Modal: Add Ticket Tier -->
    <div class="modal fade" id="addTicketModal" tabindex="-1" aria-labelledby="addTicketModalLabel" aria-hidden="true">
        <div class="modal-dialog">
            <div class="modal-content rounded-4 border-0 shadow">
                <form action="${pageContext.request.contextPath}/organizer/events" method="post">
                    <input type="hidden" name="action" value="add_ticket">
                    <input type="hidden" name="eventId" value="${event.id}">
                    <div class="modal-header border-bottom-0 pb-0">
                        <h5 class="modal-title fw-bold" id="addTicketModalLabel"><i class="bi bi-plus-circle text-success me-2"></i>Add Ticket Tier</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                    </div>
                    <div class="modal-body py-3">
                        <div class="mb-3">
                            <label for="addTicketType" class="form-label small fw-semibold">Tier Name</label>
                            <input type="text" class="form-control" id="addTicketType" name="ticketType" placeholder="e.g. Early Bird, Standard, VIP Pass" required>
                        </div>
                        <div class="row g-3 mb-3">
                            <div class="col-md-6">
                                <label for="addPrice" class="form-label small fw-semibold">Price (₹ INR)</label>
                                <input type="number" step="0.01" min="0" class="form-control" id="addPrice" name="price" value="0.00" required>
                                <div class="form-text small">Enter 0.00 for complimentary / free tickets.</div>
                            </div>
                            <div class="col-md-6">
                                <label for="addQuantity" class="form-label small fw-semibold">Seat Quota</label>
                                <input type="number" min="1" class="form-control" id="addQuantity" name="quantity" placeholder="e.g. 100" required>
                            </div>
                        </div>
                    </div>
                    <div class="modal-footer border-top-0 pt-0">
                        <button type="button" class="btn btn-light" data-bs-dismiss="modal">Cancel</button>
                        <button type="submit" class="btn btn-success px-4"><i class="bi bi-check-lg me-1"></i>Add Tier</button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <!-- Modal: Edit Ticket Tier -->
    <div class="modal fade" id="editTicketModal" tabindex="-1" aria-labelledby="editTicketModalLabel" aria-hidden="true">
        <div class="modal-dialog">
            <div class="modal-content rounded-4 border-0 shadow">
                <form action="${pageContext.request.contextPath}/organizer/events" method="post">
                    <input type="hidden" name="action" value="edit_ticket">
                    <input type="hidden" name="eventId" value="${event.id}">
                    <input type="hidden" id="editTicketId" name="ticketId" value="">
                    <div class="modal-header border-bottom-0 pb-0">
                        <h5 class="modal-title fw-bold" id="editTicketModalLabel"><i class="bi bi-pencil text-primary me-2"></i>Edit Ticket Tier</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                    </div>
                    <div class="modal-body py-3">
                        <div class="mb-3">
                            <label for="editTicketType" class="form-label small fw-semibold">Tier Name</label>
                            <input type="text" class="form-control" id="editTicketType" name="ticketType" required>
                        </div>
                        <div class="row g-3 mb-3">
                            <div class="col-md-6">
                                <label for="editPrice" class="form-label small fw-semibold">Price (₹ INR)</label>
                                <input type="number" step="0.01" min="0" class="form-control" id="editPrice" name="price" required>
                            </div>
                            <div class="col-md-6">
                                <label for="editQuantity" class="form-label small fw-semibold">Seat Quota</label>
                                <input type="number" min="1" class="form-control" id="editQuantity" name="quantity" required>
                                <div id="editSoldNote" class="form-text small text-muted"></div>
                            </div>
                        </div>
                    </div>
                    <div class="modal-footer border-top-0 pt-0">
                        <button type="button" class="btn btn-light" data-bs-dismiss="modal">Cancel</button>
                        <button type="submit" class="btn btn-primary px-4"><i class="bi bi-save me-1"></i>Save Changes</button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <!-- Modal: Delete Ticket Tier Confirmation -->
    <div class="modal fade" id="deleteTicketModal" tabindex="-1" aria-labelledby="deleteTicketModalLabel" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content rounded-4 border-0 shadow">
                <form action="${pageContext.request.contextPath}/organizer/events" method="post">
                    <input type="hidden" name="action" value="delete_ticket">
                    <input type="hidden" name="eventId" value="${event.id}">
                    <input type="hidden" id="deleteTicketId" name="ticketId" value="">
                    <div class="modal-header border-bottom-0 pb-0">
                        <h5 class="modal-title fw-bold text-danger" id="deleteTicketModalLabel"><i class="bi bi-trash-fill me-2"></i>Delete Ticket Tier</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                    </div>
                    <div class="modal-body py-3">
                        <p class="mb-1">Are you sure you want to delete the ticket tier <strong id="deleteTicketTypeName"></strong>?</p>
                        <p class="text-muted small mb-0">This tier will be permanently removed from this event. Note: Tiers with already sold tickets cannot be deleted.</p>
                    </div>
                    <div class="modal-footer border-top-0 pt-0">
                        <button type="button" class="btn btn-light" data-bs-dismiss="modal">Cancel</button>
                        <button type="submit" class="btn btn-danger"><i class="bi bi-trash-fill me-1"></i>Delete Tier</button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <!-- Bootstrap 5 JS Bundle -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js" integrity="sha384-YvpcrYf0tY3lHB60NNkmXc5s9fDVZLESaAA55NDzOxhy9GkcIdslK1eN7N6jIeHz" crossorigin="anonymous"></script>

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
