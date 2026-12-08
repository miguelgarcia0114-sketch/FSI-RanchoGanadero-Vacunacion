
import com.mysql.jdbc.CallableStatement;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.sql.PreparedStatement;

public class UsuarioDAO {

    private Connection con;

    private final String user = "root";
    private final String pswd = "";

    public boolean conectar(String db) {
        try {
            String url = "jdbc:mysql://127.0.0.1:3306/" + db
                    + "?useSSL=false&serverTimezone=UTC"
                    + "&allowPublicKeyRetrieval=true";

            con = DriverManager.getConnection(url, user, pswd);
            return true;

        } catch (SQLException e) {
            System.out.println(e.getMessage());
            return false;
        }
    }

    public boolean desconectar() {
        try {
            if (con != null) {
                con.close();
            }

            return true;

        } catch (SQLException e) {
            System.out.println(e.getMessage());
            return false;
        }
    }

    public boolean insertar(String nombre, String usuario, String contrasena, int idRol, String estado) {
        String sql = "{CALL insertar_usuario(?, ?, ?, ?, ?)}";

        try (CallableStatement cs = (CallableStatement) con.prepareCall(sql)) {
            cs.setString(1, nombre);
            cs.setString(2, usuario);
            cs.setString(3, contrasena);
            cs.setInt(4, idRol);
            cs.setString(5, estado);
            cs.execute();
            return true;

        } catch (SQLException e) {
            return false;
        }
    }

    public boolean actualizar(int idUsuario, String nombre, String usuario, String contrasena, int idRol, String estado) {
        String sql = "{CALL actualizar_usuario(?, ?, ?, ?, ?, ?)}";

        try (CallableStatement cs = (CallableStatement) con.prepareCall(sql)) {
            cs.setInt(1, idUsuario);
            cs.setString(2, nombre);
            cs.setString(3, usuario);
            cs.setString(4, contrasena);
            cs.setInt(5, idRol);
            cs.setString(6, estado);
            cs.execute();
            return true;

        } catch (SQLException e) {
            return false;
        }
    }

    public boolean eliminar(int id) {
        String sql = "{CALL eliminar_usuario(?)}";

        try (CallableStatement cs = (CallableStatement) con.prepareCall(sql)) {
            cs.setInt(1, id);
            return cs.executeUpdate() > 0;

        } catch (SQLException ex) {
            return false;
        }

    }

}
