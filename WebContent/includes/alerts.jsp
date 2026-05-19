<%
String flashType = (String) session.getAttribute("flashType");
String flashMessage = (String) session.getAttribute("flashMessage");
if (flashMessage != null && !flashMessage.trim().isEmpty()) {
    String alertClass = "alert-info";
    if ("success".equalsIgnoreCase(flashType)) {
        alertClass = "alert-success";
    } else if ("error".equalsIgnoreCase(flashType)) {
        alertClass = "alert-danger";
    } else if ("warning".equalsIgnoreCase(flashType)) {
        alertClass = "alert-warning";
    }
%>
<div class="container mt-3">
    <div class="alert <%=alertClass%> alert-dismissible fade show shadow-sm" role="alert">
        <%=flashMessage%>
        <button type="button" class="close" data-dismiss="alert" aria-label="Close">
            <span aria-hidden="true">&times;</span>
        </button>
    </div>
</div>
<%
    session.removeAttribute("flashType");
    session.removeAttribute("flashMessage");
}
%>
