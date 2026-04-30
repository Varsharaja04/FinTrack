package com.expense.controller;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import com.expense.util.DBconnection;

@WebServlet("/login")
public class LoginServlet extends HttpServlet {

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // ✅ If already logged in, go to dashboard
        HttpSession session = request.getSession(false);
        if (session != null && session.getAttribute("user") != null) {
            response.sendRedirect("dashboard.jsp");
            return;
        }
        response.sendRedirect("login.jsp");
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String email    = request.getParameter("email");
        String password = request.getParameter("password");
        String remember = request.getParameter("remember");

        try {
            Connection con = DBconnection.getConnection();
            PreparedStatement ps = con.prepareStatement(
                "SELECT * FROM users WHERE email=? AND password=?");
            ps.setString(1, email);
            ps.setString(2, password);
            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                // ✅ Invalidate old session first, create fresh one
                HttpSession oldSession = request.getSession(false);
                if (oldSession != null) oldSession.invalidate();

                HttpSession session = request.getSession(true);
                session.setAttribute("user",     email);
                session.setAttribute("userName", rs.getString("name"));
                session.setMaxInactiveInterval(30 * 60); // 30 minutes

                if (remember != null) {
                    Cookie emailCookie = new Cookie("email",    email);
                    Cookie passCookie  = new Cookie("password", password);
                    emailCookie.setMaxAge(7 * 24 * 60 * 60);
                    passCookie.setMaxAge(7  * 24 * 60 * 60);
                    response.addCookie(emailCookie);
                    response.addCookie(passCookie);
                } else {
                    Cookie emailCookie = new Cookie("email",    "");
                    Cookie passCookie  = new Cookie("password", "");
                    emailCookie.setMaxAge(0);
                    passCookie.setMaxAge(0);
                    response.addCookie(emailCookie);
                    response.addCookie(passCookie);
                }

                // ✅ Prevent browser from caching dashboard
                response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
                response.setHeader("Pragma",        "no-cache");
                response.setDateHeader("Expires",   0);
                response.sendRedirect("dashboard.jsp");
            } else {
                response.sendRedirect("login.jsp?error=1");
            }

            rs.close();
            ps.close();
            con.close();

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("login.jsp?error=1");
        }
    }
}