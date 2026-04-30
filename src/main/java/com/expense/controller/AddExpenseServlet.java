package com.expense.controller;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Date;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import com.expense.util.DBconnection;

@WebServlet("/addExpense")
public class AddExpenseServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String title     = request.getParameter("title");
        String amountStr = request.getParameter("amount");
        String category  = request.getParameter("category");
        String type      = request.getParameter("type");
        String dateStr   = request.getParameter("transaction_date");

        // ✅ Session stores email (String)
        HttpSession session = request.getSession(false);
        String email = (String) session.getAttribute("user");

        // ✅ For Income, category is null — default it
        if (category == null || category.trim().isEmpty()) {
            category = "Income";
        }

        try {
            double amount = Double.parseDouble(amountStr);
            Date sqlDate  = Date.valueOf(dateStr);

            Connection con = DBconnection.getConnection();

            // ✅ Step 1: Get user_id from users table using email
            int userId = -1;
            PreparedStatement userPs = con.prepareStatement(
                "SELECT id FROM users WHERE email = ?");
            userPs.setString(1, email);
            ResultSet rs = userPs.executeQuery();
            if (rs.next()) {
                userId = rs.getInt("id");
            }
            rs.close();
            userPs.close();

            if (userId == -1) {
                response.getWriter().println("Error: User not found.");
                return;
            }

            // ✅ Step 2: Insert with user_id
            String sql = "INSERT INTO finance (user_id, title, amount, category, type, transaction_date) " +
                         "VALUES (?, ?, ?, ?, ?, ?)";
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setInt(1, userId);
            ps.setString(2, title);
            ps.setDouble(3, amount);
            ps.setString(4, category);
            ps.setString(5, type);
            ps.setDate(6, sqlDate);

            ps.executeUpdate();
            ps.close();
            con.close();

            response.sendRedirect("viewExpense.jsp");

        } catch (Exception e) {
            e.printStackTrace();
            response.getWriter().println("Error: " + e.getMessage());
        }
    }
}