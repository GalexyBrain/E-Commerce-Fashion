package val.shop.servlet;

import java.io.IOException;
import java.sql.SQLException;
import java.util.regex.Pattern;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import val.shop.connection.DbCon;
import val.shop.dao.UserDao;
import val.shop.model.User;

@WebServlet("/user-register")
public class RegisterServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private static final Pattern EMAIL_PATTERN = Pattern.compile("^[A-Za-z0-9+_.-]+@[A-Za-z0-9.-]+$");

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession();

        String fullName = clean(request.getParameter("full-name"));
        String email = clean(request.getParameter("email")).toLowerCase();
        String password = request.getParameter("password");
        String confirmPassword = request.getParameter("confirm-password");

        if (fullName.length() < 3) {
            setFlash(session, "error", "Full name must contain at least 3 characters.");
            response.sendRedirect("register.jsp");
            return;
        }

        if (!EMAIL_PATTERN.matcher(email).matches()) {
            setFlash(session, "error", "Please enter a valid email address.");
            response.sendRedirect("register.jsp");
            return;
        }

        if (password == null || password.length() < 6) {
            setFlash(session, "error", "Password must contain at least 6 characters.");
            response.sendRedirect("register.jsp");
            return;
        }

        if (!password.equals(confirmPassword)) {
            setFlash(session, "error", "Password and confirm password do not match.");
            response.sendRedirect("register.jsp");
            return;
        }

        try {
            UserDao userDao = new UserDao(DbCon.getConnection());
            if (userDao.emailExists(email)) {
                setFlash(session, "error", "An account already exists with this email. Please login instead.");
                response.sendRedirect("register.jsp");
                return;
            }

            User user = new User(fullName, email, password);
            if (userDao.registerUser(user)) {
                setFlash(session, "success", "Registration successful. Please login to continue.");
                response.sendRedirect("login.jsp");
                return;
            }

            setFlash(session, "error", "Registration failed. Please try again.");
            response.sendRedirect("register.jsp");
        } catch (ClassNotFoundException | SQLException e) {
            System.err.println("Registration error: " + e.getMessage());
            setFlash(session, "error", "Registration is temporarily unavailable. Please try again.");
            response.sendRedirect("register.jsp");
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.sendRedirect("register.jsp");
    }

    private String clean(String value) {
        return value == null ? "" : value.trim();
    }

    private void setFlash(HttpSession session, String type, String message) {
        session.setAttribute("flashType", type);
        session.setAttribute("flashMessage", message);
    }
}
