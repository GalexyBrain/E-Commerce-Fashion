package val.shop.servlet;

import java.io.IOException;
import java.sql.SQLException;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import val.shop.connection.DbCon;
import val.shop.dao.UserDao;
import val.shop.model.User;

@WebServlet("/user-login")
public class LoginServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession();

        String email = clean(request.getParameter("login-email"));
        String password = request.getParameter("login-password");

        if (email.isEmpty() || password == null || password.trim().isEmpty()) {
            setFlash(session, "error", "Please enter both email and password.");
            response.sendRedirect("login.jsp");
            return;
        }

        try {
            UserDao userDao = new UserDao(DbCon.getConnection());
            User user = userDao.userLogin(email, password);
            if (user != null) {
                session.setAttribute("auth", user);
                setFlash(session, "success", "Welcome back, " + user.getName() + "!");
                response.sendRedirect("index.jsp");
                return;
            }

            setFlash(session, "error", "Invalid email or password.");
            response.sendRedirect("login.jsp");
        } catch (ClassNotFoundException | SQLException e) {
            System.err.println("Login error: " + e.getMessage());
            setFlash(session, "error", "Login is temporarily unavailable. Please try again.");
            response.sendRedirect("login.jsp");
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.sendRedirect("login.jsp");
    }

    private String clean(String value) {
        return value == null ? "" : value.trim();
    }

    private void setFlash(HttpSession session, String type, String message) {
        session.setAttribute("flashType", type);
        session.setAttribute("flashMessage", message);
    }
}
