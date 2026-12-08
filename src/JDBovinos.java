import java.awt.Frame;
import java.io.File;
import java.nio.file.Files;
import java.time.LocalDate;
import javax.swing.ImageIcon;
import javax.swing.JFileChooser;
import javax.swing.JOptionPane;

public class JDBovinos extends javax.swing.JDialog {

    Conexion2 cnx;
    String ruta = "";
    String id = "";
    String todo = "SELECT a.id_animal AS id, a.fotoa AS foto, a.arete_siniiga AS arete, a.nombre_apodo AS nombre, "
            + "a.raza, a.sexo, a.fecha_nacimiento AS nacimiento, a.peso_kg AS peso, p.nombre AS potrero, a.estado "
            + "FROM animales a JOIN potreros p ON p.id_potrero = a.id_potrero "
            + "WHERE a.especie = 'Bovino' ORDER BY a.id_animal";

    public JDBovinos(Frame parent, boolean modal, Conexion2 cnx) {
        super(parent, modal);
        this.cnx = cnx;
        initComponents();
        setLocationRelativeTo(parent);
        TConsultas.setRowHeight(90);
        cnx.seleccionar("SELECT nombre FROM potreros ORDER BY nombre", jcPotrero);
        cargar();
    }

    void cargar() {
        cnx.entablar(todo, TConsultas, 5, 10, 12, 15, 15, 6, 12, 8, 20, 10);
    }

    String t(int f, int c) {
        Object o = TConsultas.getValueAt(f, c);
        return o == null ? "" : o.toString();
    }

    void limpiar() {
        id = "";
        ruta = "";
        jtArete.setText("");
        jtNombre.setText("");
        jtRaza.setText("");
        jtNacimiento.setText("");
        jtPeso.setText("");
        jtObservaciones.setText("");
        LFoto.setIcon(null);
    }

    void ejecutar(String accion) {
        try {
            Object[] v = new Object[13];
            v[0] = accion;
            if (!id.isEmpty()) {
                v[1] = Integer.valueOf(id);
            }
            if (!accion.equals("DELETE")) {
                String potrero = cnx.buscarDato("potreros", "id_potrero", "nombre", "" + jcPotrero.getSelectedItem());
                v[2] = Integer.valueOf(potrero);
                v[3] = jtArete.getText();
                v[4] = jtNombre.getText().isEmpty() ? null : jtNombre.getText();
                v[5] = "Bovino";
                v[6] = jtRaza.getText();
                v[7] = jcSexo.getSelectedItem();
                v[8] = LocalDate.parse(jtNacimiento.getText());
                v[9] = jtPeso.getText().isEmpty() ? null : Double.valueOf(jtPeso.getText());
                v[10] = jcEstado.getSelectedItem();
                v[11] = ruta.isEmpty() ? null : Files.readAllBytes(new File(ruta).toPath());
                v[12] = jtObservaciones.getText();
            }
            Object[] r = cnx.ejecutarCRUD("gestionar_animal", v);
            JOptionPane.showMessageDialog(this, r[1]);
            if ((int) r[0] == 1) {
                limpiar();
                cargar();
            }
        } catch (Exception e) {
            JOptionPane.showMessageDialog(this, "Revisa los datos (fecha AAAA-MM-DD, peso numerico, foto)");
        }
    }

    @SuppressWarnings("unchecked")
    // <editor-fold defaultstate="collapsed" desc="Generated Code">//GEN-BEGIN:initComponents
    private void initComponents() {

        jPanel1 = new javax.swing.JPanel();
        jLabel1 = new javax.swing.JLabel();
        jLabel2 = new javax.swing.JLabel();
        jtArete = new javax.swing.JTextField();
        jLabel3 = new javax.swing.JLabel();
        jtNombre = new javax.swing.JTextField();
        jLabel4 = new javax.swing.JLabel();
        jtRaza = new javax.swing.JTextField();
        jLabel5 = new javax.swing.JLabel();
        jcSexo = new javax.swing.JComboBox<>();
        jLabel6 = new javax.swing.JLabel();
        jtNacimiento = new javax.swing.JTextField();
        jLabel7 = new javax.swing.JLabel();
        jtPeso = new javax.swing.JTextField();
        jLabel8 = new javax.swing.JLabel();
        jcPotrero = new javax.swing.JComboBox<>();
        jLabel9 = new javax.swing.JLabel();
        jcEstado = new javax.swing.JComboBox<>();
        jLabel10 = new javax.swing.JLabel();
        jtObservaciones = new javax.swing.JTextField();
        LFoto = new javax.swing.JLabel();
        btnAbrirFoto = new javax.swing.JButton();
        btnRegistrar = new javax.swing.JButton();
        btnModificar = new javax.swing.JButton();
        btnBorrar = new javax.swing.JButton();
        btnLimpiar = new javax.swing.JButton();
        jScrollPane1 = new javax.swing.JScrollPane();
        TConsultas = new javax.swing.JTable();

        setDefaultCloseOperation(javax.swing.WindowConstants.DISPOSE_ON_CLOSE);
        setTitle("Bovinos");
        setResizable(false);
        getContentPane().setLayout(null);

        jPanel1.setBackground(new java.awt.Color(102, 51, 153));
        jPanel1.setLayout(null);

        jLabel1.setText("BOVINOS");
        jLabel1.setForeground(new java.awt.Color(255, 255, 255));
        jLabel1.setFont(new java.awt.Font("Segoe UI", 1, 26)); // NOI18N
        jPanel1.add(jLabel1);
        jLabel1.setBounds(20, 10, 300, 40);

        getContentPane().add(jPanel1);
        jPanel1.setBounds(0, 0, 1100, 60);

        jLabel2.setText("Arete:");
        getContentPane().add(jLabel2);
        jLabel2.setBounds(20, 80, 110, 25);
        getContentPane().add(jtArete);
        jtArete.setBounds(135, 80, 190, 28);

        jLabel3.setText("Nombre:");
        getContentPane().add(jLabel3);
        jLabel3.setBounds(20, 120, 110, 25);
        getContentPane().add(jtNombre);
        jtNombre.setBounds(135, 120, 190, 28);

        jLabel4.setText("Raza:");
        getContentPane().add(jLabel4);
        jLabel4.setBounds(20, 160, 110, 25);
        getContentPane().add(jtRaza);
        jtRaza.setBounds(135, 160, 190, 28);

        jLabel5.setText("Sexo:");
        getContentPane().add(jLabel5);
        jLabel5.setBounds(20, 200, 110, 25);

        jcSexo.setModel(new javax.swing.DefaultComboBoxModel<>(new String[] { "M", "H" }));
        getContentPane().add(jcSexo);
        jcSexo.setBounds(135, 200, 190, 28);

        jLabel6.setText("Nacimiento:");
        getContentPane().add(jLabel6);
        jLabel6.setBounds(20, 240, 110, 25);
        getContentPane().add(jtNacimiento);
        jtNacimiento.setBounds(135, 240, 190, 28);

        jLabel7.setText("Peso (kg):");
        getContentPane().add(jLabel7);
        jLabel7.setBounds(20, 280, 110, 25);
        getContentPane().add(jtPeso);
        jtPeso.setBounds(135, 280, 190, 28);

        jLabel8.setText("Potrero:");
        getContentPane().add(jLabel8);
        jLabel8.setBounds(20, 320, 110, 25);

        jcPotrero.setModel(new javax.swing.DefaultComboBoxModel<>(new String[] { "Potrero" }));
        getContentPane().add(jcPotrero);
        jcPotrero.setBounds(135, 320, 190, 28);

        jLabel9.setText("Estado:");
        getContentPane().add(jLabel9);
        jLabel9.setBounds(20, 360, 110, 25);

        jcEstado.setModel(new javax.swing.DefaultComboBoxModel<>(new String[] { "Activo", "Vendido", "Muerto", "Cuarentena" }));
        getContentPane().add(jcEstado);
        jcEstado.setBounds(135, 360, 190, 28);

        jLabel10.setText("Observaciones:");
        getContentPane().add(jLabel10);
        jLabel10.setBounds(20, 400, 110, 25);
        getContentPane().add(jtObservaciones);
        jtObservaciones.setBounds(135, 400, 190, 28);

        LFoto.setHorizontalAlignment(javax.swing.SwingConstants.CENTER);
        LFoto.setBorder(javax.swing.BorderFactory.createLineBorder(new java.awt.Color(0, 0, 0)));
        getContentPane().add(LFoto);
        LFoto.setBounds(350, 80, 200, 200);

        btnAbrirFoto.setText("Abrir foto");
        btnAbrirFoto.addActionListener(new java.awt.event.ActionListener() {
            public void actionPerformed(java.awt.event.ActionEvent evt) {
                btnAbrirFotoActionPerformed(evt);
            }
        });
        getContentPane().add(btnAbrirFoto);
        btnAbrirFoto.setBounds(350, 290, 200, 30);

        btnRegistrar.setText("Registrar");
        btnRegistrar.addActionListener(new java.awt.event.ActionListener() {
            public void actionPerformed(java.awt.event.ActionEvent evt) {
                btnRegistrarActionPerformed(evt);
            }
        });
        getContentPane().add(btnRegistrar);
        btnRegistrar.setBounds(600, 80, 140, 35);

        btnModificar.setText("Modificar");
        btnModificar.addActionListener(new java.awt.event.ActionListener() {
            public void actionPerformed(java.awt.event.ActionEvent evt) {
                btnModificarActionPerformed(evt);
            }
        });
        getContentPane().add(btnModificar);
        btnModificar.setBounds(600, 130, 140, 35);

        btnBorrar.setText("Borrar");
        btnBorrar.addActionListener(new java.awt.event.ActionListener() {
            public void actionPerformed(java.awt.event.ActionEvent evt) {
                btnBorrarActionPerformed(evt);
            }
        });
        getContentPane().add(btnBorrar);
        btnBorrar.setBounds(600, 180, 140, 35);

        btnLimpiar.setText("Limpiar");
        btnLimpiar.addActionListener(new java.awt.event.ActionListener() {
            public void actionPerformed(java.awt.event.ActionEvent evt) {
                btnLimpiarActionPerformed(evt);
            }
        });
        getContentPane().add(btnLimpiar);
        btnLimpiar.setBounds(600, 230, 140, 35);

        TConsultas.setModel(new javax.swing.table.DefaultTableModel(
            new Object [][] {

            },
            new String [] {
                "ID", "FOTO", "ARETE", "NOMBRE", "RAZA", "SEXO", "NACIMIENTO", "PESO", "POTRERO", "ESTADO"
            }
        ) {
            boolean[] canEdit = new boolean [] {
                false, false, false, false, false, false, false, false, false, false
            };

            public boolean isCellEditable(int rowIndex, int columnIndex) {
                return canEdit [columnIndex];
            }
        });
        TConsultas.addMouseListener(new java.awt.event.MouseAdapter() {
            public void mousePressed(java.awt.event.MouseEvent evt) {
                TConsultasMousePressed(evt);
            }
        });
        jScrollPane1.setViewportView(TConsultas);

        getContentPane().add(jScrollPane1);
        jScrollPane1.setBounds(20, 450, 1060, 200);
    }// </editor-fold>//GEN-END:initComponents

    private void btnAbrirFotoActionPerformed(java.awt.event.ActionEvent evt) {
        JFileChooser fc = new JFileChooser();
        if (fc.showOpenDialog(this) == JFileChooser.APPROVE_OPTION) {
            ruta = fc.getSelectedFile().getAbsolutePath();
            LFoto.setIcon(new ImageIcon(new ImageIcon(ruta).getImage().getScaledInstance(200, 200, java.awt.Image.SCALE_SMOOTH)));
        }
    }

    private void btnRegistrarActionPerformed(java.awt.event.ActionEvent evt) {
        id = "";
        ejecutar("INSERT");
    }

    private void btnModificarActionPerformed(java.awt.event.ActionEvent evt) {
        ejecutar("UPDATE");
    }

    private void btnBorrarActionPerformed(java.awt.event.ActionEvent evt) {
        ejecutar("DELETE");
    }

    private void btnLimpiarActionPerformed(java.awt.event.ActionEvent evt) {
        limpiar();
    }

    private void TConsultasMousePressed(java.awt.event.MouseEvent evt) {
        int f = TConsultas.getSelectedRow();
        id = t(f, 0);
        jtArete.setText(t(f, 2));
        jtNombre.setText(t(f, 3));
        jtRaza.setText(t(f, 4));
        jcSexo.setSelectedItem(t(f, 5));
        jtNacimiento.setText(t(f, 6));
        jtPeso.setText(t(f, 7));
        jcPotrero.setSelectedItem(t(f, 8));
        jcEstado.setSelectedItem(t(f, 9));
        jtObservaciones.setText(cnx.obtenerDato("SELECT observaciones FROM animales WHERE id_animal = " + id));
        ruta = "";
        LFoto.setIcon(null);
    }

    // Variables declaration - do not modify//GEN-BEGIN:variables
    private javax.swing.JLabel LFoto;
    private javax.swing.JTable TConsultas;
    private javax.swing.JButton btnAbrirFoto;
    private javax.swing.JButton btnBorrar;
    private javax.swing.JButton btnLimpiar;
    private javax.swing.JButton btnModificar;
    private javax.swing.JButton btnRegistrar;
    private javax.swing.JLabel jLabel1;
    private javax.swing.JLabel jLabel10;
    private javax.swing.JLabel jLabel2;
    private javax.swing.JLabel jLabel3;
    private javax.swing.JLabel jLabel4;
    private javax.swing.JLabel jLabel5;
    private javax.swing.JLabel jLabel6;
    private javax.swing.JLabel jLabel7;
    private javax.swing.JLabel jLabel8;
    private javax.swing.JLabel jLabel9;
    private javax.swing.JPanel jPanel1;
    private javax.swing.JScrollPane jScrollPane1;
    private javax.swing.JComboBox<String> jcEstado;
    private javax.swing.JComboBox<String> jcPotrero;
    private javax.swing.JComboBox<String> jcSexo;
    private javax.swing.JTextField jtArete;
    private javax.swing.JTextField jtNacimiento;
    private javax.swing.JTextField jtNombre;
    private javax.swing.JTextField jtObservaciones;
    private javax.swing.JTextField jtPeso;
    private javax.swing.JTextField jtRaza;
    // End of variables declaration//GEN-END:variables
}
