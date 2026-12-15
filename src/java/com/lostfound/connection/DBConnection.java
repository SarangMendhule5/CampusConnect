package com.lostfound.connection;

import java.sql.Connection;
import java.sql.DriverManager;

public class DBConnection {

    public static Connection getConnection() {

        Connection con = null;

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");

      String url = "jdbc:mysql://localhost:3307/campusretain?useSSL=false&serverTimezone=UTC";
       String user = "root";
       String pass = "Sarang@2003";

            con = DriverManager.getConnection(url, user, pass);

            System.out.println("Database Connected Successfully!");

        } catch (Exception e) {
            System.out.println("Database Connection Failed!");
            e.printStackTrace();
        }

        return con;
    }
}