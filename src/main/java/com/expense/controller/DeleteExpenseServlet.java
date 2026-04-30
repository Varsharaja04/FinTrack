package com.expense.controller;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import com.expense.util.DBconnection;

@WebServlet("/deleteExpense")
public class DeleteExpenseServlet extends HttpServlet {
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        int id = Integer.parseInt(request.getParameter("id"));

        try {
            Connection con = DBconnection.getConnection();
            PreparedStatement ps = con.prepareStatement(
                "DELETE FROM finance WHERE id=?");
            ps.setInt(1, id);
            ps.executeUpdate();
            ps.close(); con.close();
        } catch(Exception e) {
            e.printStackTrace();
        }
        response.sendRedirect("viewExpense.jsp");
    }
}