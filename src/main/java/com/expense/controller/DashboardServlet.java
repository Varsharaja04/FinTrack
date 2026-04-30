package com.expense.controller;

import java.io.IOException;
import java.sql.*;
import java.util.*;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

import com.expense.util.DBconnection;
import com.google.gson.Gson;

@WebServlet("/dashboardData")
public class DashboardServlet extends HttpServlet {

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        String user = (session != null) ? (String) session.getAttribute("user") : null;

        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");

        Map<String, Object> result = new HashMap<>();
        List<String> dailyLabels  = new ArrayList<>();
        List<Float>  dailyIncome  = new ArrayList<>();
        List<Float>  dailyExpense = new ArrayList<>();
        List<String> monthLabels  = new ArrayList<>();
        List<Float>  monthIncome  = new ArrayList<>();
        List<Float>  monthExpense = new ArrayList<>();
        List<String> yearLabels   = new ArrayList<>();
        List<Float>  yearIncome   = new ArrayList<>();
        List<Float>  yearExpense  = new ArrayList<>();
        float totalIncome = 0, totalExpense = 0;

        if (user == null) {
            result.put("error", "Not logged in");
            response.getWriter().write(new Gson().toJson(result));
            return;
        }

        try {
            Connection con = DBconnection.getConnection();

            // DAILY - Last 7 days
            String dailySql =
                "SELECT transaction_date, " +
                "SUM(CASE WHEN type='Income' THEN amount ELSE 0 END) as income, " +
                "SUM(CASE WHEN type='Expense' THEN amount ELSE 0 END) as expense " +
                "FROM finance WHERE user_id=(SELECT id FROM users WHERE email=?) " +
                "AND transaction_date >= CURRENT_DATE - INTERVAL '7 day' " +
                "GROUP BY transaction_date ORDER BY transaction_date";
            PreparedStatement psDaily = con.prepareStatement(dailySql);
            psDaily.setString(1, user);
            ResultSet rsDaily = psDaily.executeQuery();
            while (rsDaily.next()) {
                dailyLabels.add(rsDaily.getDate("transaction_date").toString());
                dailyIncome.add(rsDaily.getFloat("income"));
                dailyExpense.add(rsDaily.getFloat("expense"));
            }
            rsDaily.close(); psDaily.close();

            // MONTHLY
            String monthSql =
                "SELECT TO_CHAR(DATE_TRUNC('month', transaction_date), 'Mon YYYY') as month, " +
                "SUM(CASE WHEN type='Income' THEN amount ELSE 0 END) as income, " +
                "SUM(CASE WHEN type='Expense' THEN amount ELSE 0 END) as expense " +
                "FROM finance WHERE user_id=(SELECT id FROM users WHERE email=?) " +
                "GROUP BY DATE_TRUNC('month', transaction_date) " +
                "ORDER BY DATE_TRUNC('month', transaction_date)";
            PreparedStatement psMonth = con.prepareStatement(monthSql);
            psMonth.setString(1, user);
            ResultSet rsMonth = psMonth.executeQuery();
            while (rsMonth.next()) {
                monthLabels.add(rsMonth.getString("month"));
                float inc = rsMonth.getFloat("income");
                float exp = rsMonth.getFloat("expense");
                monthIncome.add(inc);
                monthExpense.add(exp);
                totalIncome  += inc;
                totalExpense += exp;
            }
            rsMonth.close(); psMonth.close();

            // YEARLY
            String yearSql =
                "SELECT EXTRACT(YEAR FROM transaction_date)::int as year, " +
                "SUM(CASE WHEN type='Income' THEN amount ELSE 0 END) as income, " +
                "SUM(CASE WHEN type='Expense' THEN amount ELSE 0 END) as expense " +
                "FROM finance WHERE user_id=(SELECT id FROM users WHERE email=?) " +
                "GROUP BY year ORDER BY year";
            PreparedStatement psYear = con.prepareStatement(yearSql);
            psYear.setString(1, user);
            ResultSet rsYear = psYear.executeQuery();
            while (rsYear.next()) {
                yearLabels.add(String.valueOf(rsYear.getInt("year")));
                yearIncome.add(rsYear.getFloat("income"));
                yearExpense.add(rsYear.getFloat("expense"));
            }
            rsYear.close(); psYear.close();
            con.close();

        } catch (Exception e) {
            e.printStackTrace();
            result.put("error", e.getMessage());
        }

        result.put("dailyLabels",  dailyLabels);
        result.put("dailyIncome",  dailyIncome);
        result.put("dailyExpense", dailyExpense);
        result.put("monthLabels",  monthLabels);
        result.put("monthIncome",  monthIncome);
        result.put("monthExpense", monthExpense);
        result.put("yearLabels",   yearLabels);
        result.put("yearIncome",   yearIncome);
        result.put("yearExpense",  yearExpense);
        result.put("totalIncome",  totalIncome);
        result.put("totalExpense", totalExpense);
        result.put("balance",      totalIncome - totalExpense);

        response.getWriter().write(new Gson().toJson(result));
    }
}