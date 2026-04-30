package com.expense.controller;

import java.io.IOException;
import java.sql.*;
import java.util.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import com.expense.util.DBconnection;
import com.google.gson.Gson;

@WebServlet("/getTransactions")
public class GetTransactionsServlet extends HttpServlet {
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        String user = (session != null) ? (String) session.getAttribute("user") : null;

        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");

        List<Map<String, String>> transactions = new ArrayList<>();

        if (user == null) {
            response.getWriter().write("[]");
            return;
        }

        try {
            Connection con = DBconnection.getConnection();
            PreparedStatement ps = con.prepareStatement(
                "SELECT * FROM finance WHERE user_id=(SELECT id FROM users WHERE email=?) ORDER BY transaction_date DESC");
            ps.setString(1, user);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                Map<String, String> row = new LinkedHashMap<>();
                row.put("id",       String.valueOf(rs.getInt("id")));
                row.put("title",    rs.getString("title"));
                row.put("amount",   String.format("%.2f", rs.getDouble("amount")));
                row.put("type",     rs.getString("type"));
                row.put("category", rs.getString("category"));
                row.put("date",     rs.getDate("transaction_date").toString());
                transactions.add(row);
            }
            rs.close(); ps.close(); con.close();
        } catch (Exception e) {
            e.printStackTrace();
        }

        response.getWriter().write(new Gson().toJson(transactions));
    }
}