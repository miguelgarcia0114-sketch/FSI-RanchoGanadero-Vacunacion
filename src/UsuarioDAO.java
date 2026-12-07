
import com.mysql.jdbc.Connection;
import com.mysql.jdbc.Driver;
import java.sql.DriverManager;
import java.sql.SQLException;

public class UsuarioDAO {

    Connection con;
    String user = "root";
    String pswd = "";

    public boolean conectar(String db) {
        try {
            String url = "jdbc:mysql://127.0.0.1:3306/" + db + "?useSSL=false&serverTimezone=UTC&allowPublicKeyRetrieval=true";
            Class.forName("com.mysql.jdbc.Driver").newInstance();
            con = (Connection) DriverManager.getConnection(url, user, pswd);
            return true;
            
        } catch (Exception e) {
            System.out.println("Error...");
            return false;
            
        }
    }
    
    public boolean desconectar() {
        try {
            con.close();
            return true;
        } catch (SQLException e) {
            System.out.println(e.getMessage());
            return false;
        }
    }

    public boolean insertar() {

        return false;
    }

}
