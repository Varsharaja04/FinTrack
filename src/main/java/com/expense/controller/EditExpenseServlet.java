package com.expense.controller;

import java.io.IOException;
import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import com.expense.util.DBconnection;

@WebServlet("/editExpense")
public class EditExpenseServlet extends HttpServlet {
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        int    id       = Integer.parseInt(request.getParameter("id"));
        String title    = request.getParameter("title");
        double amount   = Double.parseDouble(request.getParameter("amount"));
        String category = request.getParameter("category");
        String type     = request.getParameter("type");
        Date   date     = Date.valueOf(request.getParameter("transaction_date"));

        try {
            Connection con = DBconnection.getConnection();
            PreparedStatement ps = con.prepareStatement(
                "UPDATE finance SET title=?, amount=?, category=?, type=?, transaction_date=? WHERE id=?");
            ps.setString(1, title);
            ps.setDouble(2, amount);
            ps.setString(3, category);
            ps.setString(4, type);
            ps.setDate(5, date);
            ps.setInt(6, id);
            ps.executeUpdate();
            ps.close(); con.close();
        } catch(Exception e) {
            e.printStackTrace();
        }
        response.sendRedirect("viewExpense.jsp");
    }
}