package DAO;

import Utils.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

public class UserDAO {

    //  kiểm tra db có user không
    public boolean existUser (String username, String password) {
        String query = "select 1 from Users where username = ? and password = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(query)) {

            ps.setString(1, username);
            ps.setString(2, password);

            ResultSet rs = ps.executeQuery();
            return rs.next();

        }
        catch (Exception ex){
            ex.printStackTrace();
        }
        return false;
    }
}
