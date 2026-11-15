import javax.swing.*;
import javax.swing.border.EmptyBorder;
import javax.swing.event.ListSelectionEvent;
import java.awt.*;
import java.awt.event.KeyAdapter;
import java.awt.event.KeyEvent;
import java.awt.event.WindowAdapter;
import java.awt.event.WindowEvent;
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * Simple dependency-free Swing editor for AwesomeWM shortcuts.json.
 * Java 17+ / Java 21 recommended.
 */
public class ShortcutManager extends JFrame {
    private final Path jsonPath;
    private final List<Shortcut> shortcuts = new ArrayList<>();
    private final DefaultListModel<Shortcut> listModel = new DefaultListModel<>();
    private final JList<Shortcut> list = new JList<>(listModel);
    private final JLabel status = new JLabel(" ");
    private boolean dirty = false;

    private static final String[] ACTIONS = {
        "show_help", "screenshot", "brightness_down", "brightness_up",
        "volume_up", "volume_down", "volume_mute", "tag_prev", "tag_next", "tag_history",
        "focus_next", "focus_prev", "main_menu", "swap_next", "swap_prev",
        "screen_next", "screen_prev", "urgent_jump", "history_previous", "terminal",
        "rofi", "sc_rofi", "thunar", "yazi", "awesome_restart", "awesome_quit",
        "master_width_inc", "master_width_dec", "master_count_inc", "master_count_dec",
        "column_count_inc", "column_count_dec", "layout_next", "layout_prev",
        "restore_minimized", "run_prompt", "lua_prompt", "menubar",
        "tag_view", "tag_toggle", "tag_move", "tag_toggle_client",
        "client_fullscreen", "client_close", "client_floating", "client_master",
        "client_screen", "client_ontop", "client_minimize", "client_maximize",
        "client_maximize_vertical", "client_maximize_horizontal", "fcitx5_toggle"
    };

    public static void main(String[] args) {
        SwingUtilities.invokeLater(() -> {
            try { UIManager.setLookAndFeel(UIManager.getSystemLookAndFeelClassName()); }
            catch (Exception ignored) { }
            Path p = args.length > 0 ? Path.of(args[0]) :
                    Path.of(System.getProperty("user.home"), ".config", "awesome", "Awesome-JSONs",  "shortcuts.json");
            new ShortcutManager(p).setVisible(true);
        });
    }

    public ShortcutManager(Path jsonPath) {
        super("AwesomeWM Shortcut Manager");
        this.jsonPath = jsonPath;
        setDefaultCloseOperation(DO_NOTHING_ON_CLOSE);
        setMinimumSize(new Dimension(900, 620));
        setSize(1040, 700);
        setLocationByPlatform(true);
        buildUi();
        load();
        addWindowListener(new WindowAdapter() {
            @Override public void windowClosing(WindowEvent e) { closeApp(); }
        });
    }

    private void buildUi() {
        JPanel root = new JPanel(new BorderLayout(10, 10));
        root.setBorder(new EmptyBorder(10, 10, 10, 10));
        setContentPane(root);

        JLabel fileLabel = new JLabel("File: " + jsonPath);
        fileLabel.setToolTipText(jsonPath.toString());
        root.add(fileLabel, BorderLayout.NORTH);

        list.setFont(new Font(Font.MONOSPACED, Font.PLAIN, 13));
        list.setSelectionMode(ListSelectionModel.SINGLE_SELECTION);
        list.addListSelectionListener(this::selectionChanged);
        root.add(new JScrollPane(list), BorderLayout.CENTER);

        JPanel buttons = new JPanel(new FlowLayout(FlowLayout.LEFT, 8, 0));
        JButton add = new JButton("Add");
        JButton edit = new JButton("Edit");
        JButton duplicate = new JButton("Duplicate");
        JButton delete = new JButton("Delete");
        JButton validate = new JButton("Check Conflicts");
        JButton reload = new JButton("Reload");
        JButton save = new JButton("Save");
        JButton saveAs = new JButton("Save As...");

        add.addActionListener(e -> addShortcut());
        edit.addActionListener(e -> editSelected());
        duplicate.addActionListener(e -> duplicateSelected());
        delete.addActionListener(e -> deleteSelected());
        validate.addActionListener(e -> showConflicts(false));
        reload.addActionListener(e -> reloadWithPrompt());
        save.addActionListener(e -> save(false));
        saveAs.addActionListener(e -> save(true));

        buttons.add(add); buttons.add(edit); buttons.add(duplicate); buttons.add(delete);
        buttons.add(validate); buttons.add(reload); buttons.add(save); buttons.add(saveAs);

        JPanel bottom = new JPanel(new BorderLayout(8, 8));
        bottom.add(buttons, BorderLayout.NORTH);
        bottom.add(status, BorderLayout.SOUTH);
        root.add(bottom, BorderLayout.SOUTH);
    }

    private void selectionChanged(ListSelectionEvent e) {
        if (!e.getValueIsAdjusting()) refreshStatus();
    }

    private void refreshStatus() {
        Shortcut s = list.getSelectedValue();
        if (s == null) status.setText(shortcuts.size() + " shortcuts");
        else status.setText("Selected: " + s.display() + "   |   " + s.action);
    }

    private void load() {
        try {
            Object root = Json.parse(Files.readString(jsonPath, StandardCharsets.UTF_8));
            Map<String, Object> obj = Json.asObject(root);
            List<Object> arr = Json.asArray(obj.get("shortcuts"));
            shortcuts.clear();
            for (Object item : arr) shortcuts.add(Shortcut.from(Json.asObject(item)));
            dirty = false;
            sortAndRefresh();
            showConflicts(true);
        } catch (Exception ex) {
            JOptionPane.showMessageDialog(this,
                    "Could not load shortcuts.json:\n" + ex.getMessage(),
                    "Load error", JOptionPane.ERROR_MESSAGE);
        }
    }

    private void reloadWithPrompt() {
        if (dirty) {
            int r = JOptionPane.showConfirmDialog(this,
                    "Discard unsaved changes and reload?", "Reload",
                    JOptionPane.YES_NO_OPTION);
            if (r != JOptionPane.YES_OPTION) return;
        }
        load();
    }

    private void addShortcut() {
        Shortcut s = editDialog(null);
        if (s != null) {
            shortcuts.add(s);
            dirty = true;
            sortAndRefresh();
            list.setSelectedIndex(listModel.size() - 1);
        }
    }

    private void editSelected() {
        int i = list.getSelectedIndex();
        if (i < 0) return;
        Shortcut old = shortcuts.get(i);
        Shortcut edited = editDialog(old.copy());
        if (edited != null) {
            shortcuts.set(i, edited);
            dirty = true;
            sortAndRefresh();
            list.setSelectedValue(edited, true);
        }
    }

    private void duplicateSelected() {
        Shortcut s = list.getSelectedValue();
        if (s == null) return;
        Shortcut copy = s.copy();
        copy.id = "";
        shortcuts.add(copy);
        dirty = true;
        sortAndRefresh();
        list.setSelectedValue(copy, true);
    }

    private void deleteSelected() {
        int i = list.getSelectedIndex();
        if (i < 0) return;
        Shortcut s = listModel.get(i);
        int r = JOptionPane.showConfirmDialog(this,
                "Delete " + s.display() + "?", "Delete shortcut",
                JOptionPane.YES_NO_OPTION);
        if (r == JOptionPane.YES_OPTION) {
            shortcuts.remove(s);
            dirty = true;
            sortAndRefresh();
        }
    }

    private Shortcut editDialog(Shortcut original) {
        boolean isNew = original == null;
        Shortcut s = isNew ? new Shortcut() : original;
        JPanel panel = new JPanel(new GridBagLayout());
        GridBagConstraints g = new GridBagConstraints();
        g.insets = new Insets(5, 5, 5, 5);
        g.anchor = GridBagConstraints.WEST;
        g.fill = GridBagConstraints.HORIZONTAL;
        g.weightx = 1;

        JComboBox<String> scope = new JComboBox<>(new String[]{"global", "client"});
        scope.setSelectedItem(s.scope);
        JCheckBox superBox = new JCheckBox("Super (Mod4)", s.mods.contains("Mod4"));
        JCheckBox shiftBox = new JCheckBox("Shift", s.mods.contains("Shift"));
        JCheckBox ctrlBox = new JCheckBox("Control", s.mods.contains("Control"));
        JCheckBox altBox = new JCheckBox("Mod1", s.mods.contains("Mod1"));
        JPanel mods = new JPanel(new FlowLayout(FlowLayout.LEFT, 4, 0));
        mods.add(superBox); mods.add(shiftBox); mods.add(ctrlBox); mods.add(altBox);

        JTextField key = new JTextField(s.key == null ? "" : s.key, 18);
        JButton capture = new JButton("Capture key");
        JLabel captureHint = new JLabel("Press a key in the field");
        JPanel keyPanel = new JPanel(new BorderLayout(6, 0));
        keyPanel.add(key, BorderLayout.CENTER);
        keyPanel.add(capture, BorderLayout.EAST);
        keyPanel.add(captureHint, BorderLayout.SOUTH);
        capture.addActionListener(e -> captureKey(key));

        JComboBox<String> action = new JComboBox<>(ACTIONS);
        action.setEditable(true);
        action.setSelectedItem(s.action);
        JTextField description = new JTextField(s.description == null ? "" : s.description, 22);
        JTextField group = new JTextField(s.group == null ? "custom" : s.group, 22);
        JSpinner tag = new JSpinner(new SpinnerNumberModel(s.tag <= 0 ? 1 : s.tag, 1, 99, 1));
        JTextField displayKey = new JTextField(s.displayKey == null ? "" : s.displayKey, 10);
        JTextField id = new JTextField(s.id == null ? "" : s.id, 18);
        id.setEnabled(false);

        int row = 0;
        addRow(panel, g, row++, "Scope", scope);
        addRow(panel, g, row++, "Modifiers", mods);
        addRow(panel, g, row++, "Key", keyPanel);
        addRow(panel, g, row++, "Action", action);
        addRow(panel, g, row++, "Description", description);
        addRow(panel, g, row++, "Group", group);
        addRow(panel, g, row++, "Tag number", tag);
        addRow(panel, g, row++, "Display key (optional)", displayKey);
        addRow(panel, g, row, "ID", id);

        int result = JOptionPane.showConfirmDialog(this, panel,
                isNew ? "Add Shortcut" : "Edit Shortcut",
                JOptionPane.OK_CANCEL_OPTION,
                JOptionPane.PLAIN_MESSAGE);
        if (result != JOptionPane.OK_OPTION) return null;

        String k = key.getText().trim();
        String a = String.valueOf(action.getSelectedItem()).trim();
        if (k.isEmpty() || a.isEmpty()) {
            JOptionPane.showMessageDialog(this, "Key and action are required.", "Invalid shortcut", JOptionPane.WARNING_MESSAGE);
            return null;
        }
        s.scope = String.valueOf(scope.getSelectedItem());
        s.mods = new ArrayList<>();
        if (superBox.isSelected()) s.mods.add("Mod4");
        if (shiftBox.isSelected()) s.mods.add("Shift");
        if (ctrlBox.isSelected()) s.mods.add("Control");
        if (altBox.isSelected()) s.mods.add("Mod1");
        s.key = k;
        s.action = a;
        s.description = description.getText().trim();
        s.group = group.getText().trim().isEmpty() ? "custom" : group.getText().trim();
        s.tag = ((Number) tag.getValue()).intValue();
        s.displayKey = displayKey.getText().trim();
        return s;
    }

    private void addRow(JPanel p, GridBagConstraints g, int row, String label, Component c) {
        g.gridx = 0; g.gridy = row; g.weightx = 0;
        p.add(new JLabel(label + ":"), g);
        g.gridx = 1; g.weightx = 1;
        p.add(c, g);
    }

    private void captureKey(JTextField field) {
        field.setText("");
        field.requestFocusInWindow();
        field.addKeyListener(new KeyAdapter() {
            private boolean done = false;
            @Override public void keyPressed(KeyEvent e) {
                if (done) return;
                done = true;
                String name = keyName(e);
                if (name != null) field.setText(name);
            }
        });
    }

    private static String keyName(KeyEvent e) {
        if (e.getKeyCode() == KeyEvent.VK_PRINTSCREEN) return "Print";
        if (e.getKeyCode() == KeyEvent.VK_ENTER) return "Return";
        if (e.getKeyCode() == KeyEvent.VK_SPACE) return "space";
        if (e.getKeyCode() == KeyEvent.VK_ESCAPE) return "Escape";
        if (e.getKeyCode() == KeyEvent.VK_TAB) return "Tab";
        if (e.getKeyCode() >= KeyEvent.VK_F1 && e.getKeyCode() <= KeyEvent.VK_F24)
            return "F" + (e.getKeyCode() - KeyEvent.VK_F1 + 1);
        if (e.getKeyCode() == KeyEvent.VK_LEFT) return "Left";
        if (e.getKeyCode() == KeyEvent.VK_RIGHT) return "Right";
        if (e.getKeyCode() == KeyEvent.VK_UP) return "Up";
        if (e.getKeyCode() == KeyEvent.VK_DOWN) return "Down";
        String text = KeyEvent.getKeyText(e.getKeyCode());
        if (text == null || text.isBlank()) return null;
        if (text.length() == 1) return text.toLowerCase();
        return text.replace(' ', '_');
    }

    private void sortAndRefresh() {
        shortcuts.sort(Comparator.comparing((Shortcut s) -> s.scope)
                .thenComparing(s -> s.group, String.CASE_INSENSITIVE_ORDER)
                .thenComparing(Shortcut::display, String.CASE_INSENSITIVE_ORDER));
        listModel.clear();
        shortcuts.forEach(listModel::addElement);
        refreshStatus();
    }

    private void showConflicts(boolean silentIfNone) {
        Map<String, List<Shortcut>> conflicts = new LinkedHashMap<>();
        for (Shortcut s : shortcuts) {
            String sig = s.scope + "|" + String.join("+", s.mods) + "|" + s.key;
            conflicts.computeIfAbsent(sig, x -> new ArrayList<>()).add(s);
        }
        StringBuilder b = new StringBuilder();
        conflicts.forEach((sig, list) -> {
            if (list.size() > 1) {
                b.append(sig).append("\n");
                for (Shortcut s : list) b.append("  - ").append(s.id).append(" ").append(s.action).append("\n");
            }
        });
        if (b.length() == 0) {
            status.setText(shortcuts.size() + " shortcuts — no conflicts");
            if (!silentIfNone) JOptionPane.showMessageDialog(this, "No duplicate shortcuts found.", "Conflicts", JOptionPane.INFORMATION_MESSAGE);
        } else {
            JOptionPane.showMessageDialog(this, b.toString(), "Conflicting shortcuts", JOptionPane.WARNING_MESSAGE);
            status.setText("Conflicts detected");
        }
    }

    private void save(boolean choosePath) {
        Path target = jsonPath;
        if (choosePath) {
            JFileChooser chooser = new JFileChooser(jsonPath.toFile());
            chooser.setDialogTitle("Save shortcuts JSON");
            if (chooser.showSaveDialog(this) != JFileChooser.APPROVE_OPTION) return;
            target = chooser.getSelectedFile().toPath();
        }
        try {
            Map<String, Object> root = new LinkedHashMap<>();
            root.put("version", 1);
            root.put("description", "AwesomeWM keyboard shortcuts");
            List<Object> out = new ArrayList<>();
            int globalId = 1, clientId = 1;
            for (Shortcut s : shortcuts) {
                if (s.id == null || s.id.isBlank()) {
                    s.id = s.scope + "_" + (s.scope.equals("global") ? globalId++ : clientId++);
                }
                Map<String, Object> m = new LinkedHashMap<>();
                m.put("id", s.id); m.put("scope", s.scope); m.put("mods", new ArrayList<>(s.mods));
                m.put("key", s.key); m.put("action", s.action); m.put("description", s.description);
                m.put("group", s.group);
                if (s.tag > 0) m.put("tag", s.tag);
                if (s.displayKey != null && !s.displayKey.isBlank()) m.put("display_key", s.displayKey);
                out.add(m);
            }
            root.put("shortcuts", out);
            Files.writeString(target, Json.stringify(root) + "\n", StandardCharsets.UTF_8);
            dirty = false;
            status.setText("Saved: " + target);
        } catch (Exception ex) {
            JOptionPane.showMessageDialog(this, "Could not save:\n" + ex.getMessage(), "Save error", JOptionPane.ERROR_MESSAGE);
        }
    }

    private void closeApp() {
        if (dirty) {
            int r = JOptionPane.showConfirmDialog(this,
                    "There are unsaved changes. Exit anyway?", "Exit",
                    JOptionPane.YES_NO_OPTION);
            if (r != JOptionPane.YES_OPTION) return;
        }
        dispose();
    }

    static class Shortcut {
        String id = "";
        String scope = "global";
        List<String> mods = new ArrayList<>();
        String key = "";
        String action = "";
        String description = "";
        String group = "custom";
        int tag = 0;
        String displayKey = "";

        static Shortcut from(Map<String, Object> m) {
            Shortcut s = new Shortcut();
            s.id = Json.string(m.get("id"), "");
            s.scope = Json.string(m.get("scope"), "global");
            for (Object o : Json.asArray(m.getOrDefault("mods", List.of()))) s.mods.add(Json.string(o, ""));
            s.key = Json.string(m.get("key"), "");
            s.action = Json.string(m.get("action"), "");
            s.description = Json.string(m.get("description"), "");
            s.group = Json.string(m.get("group"), "custom");
            s.tag = Json.integer(m.get("tag"), 0);
            s.displayKey = Json.string(m.get("display_key"), "");
            return s;
        }

        Shortcut copy() {
            Shortcut x = new Shortcut();
            x.id = id; x.scope = scope; x.mods = new ArrayList<>(mods); x.key = key; x.action = action;
            x.description = description; x.group = group; x.tag = tag; x.displayKey = displayKey;
            return x;
        }

        String display() {
            String k = (displayKey != null && !displayKey.isBlank()) ? displayKey : key;
            String m = String.join("+", mods);
            return (m.isBlank() ? "" : m + "+") + k;
        }

        @Override public String toString() {
            return String.format("%-27s  %-11s  %-23s  %s", display(), scope, group, action);
        }
    }

    // Small JSON reader/writer. It is deliberately self-contained to keep the app dependency-free.
    static final class Json {
        private final String s; private int p = 0;
        private Json(String s) { this.s = s; }
        static Object parse(String s) { return new Json(s).value(); }
        static String string(Object o, String def) { return o instanceof String ? (String)o : def; }
        static int integer(Object o, int def) { return o instanceof Number ? ((Number)o).intValue() : def; }
        @SuppressWarnings("unchecked") static Map<String,Object> asObject(Object o) {
            if (!(o instanceof Map)) throw new IllegalArgumentException("Expected JSON object"); return (Map<String,Object>)o;
        }
        @SuppressWarnings("unchecked") static List<Object> asArray(Object o) {
            if (!(o instanceof List)) throw new IllegalArgumentException("Expected JSON array"); return (List<Object>)o;
        }
        private void ws() { while (p < s.length() && Character.isWhitespace(s.charAt(p))) p++; }
        private Object value() {
            ws(); if (p >= s.length()) throw err("Unexpected end");
            char c=s.charAt(p);
            if(c=='{')return object(); if(c=='[')return array(); if(c=='\"')return str();
            if(s.startsWith("true",p)){p+=4;return true;} if(s.startsWith("false",p)){p+=5;return false;}
            if(s.startsWith("null",p)){p+=4;return null;} return number();
        }
        private Map<String,Object> object(){ Map<String,Object> m=new LinkedHashMap<>(); p++; ws(); if(ch('}'))return m; while(true){ws(); String k=str(); ws(); need(':'); Object v=value(); m.put(k,v); ws(); if(ch('}'))return m; need(',');} }
        private List<Object> array(){ List<Object> a=new ArrayList<>(); p++; ws(); if(ch(']'))return a; while(true){a.add(value());ws();if(ch(']'))return a;need(',');} }
        private String str(){ need('"'); StringBuilder b=new StringBuilder(); while(p<s.length()){char c=s.charAt(p++); if(c=='"')return b.toString(); if(c!='\\'){b.append(c);continue;} if(p>=s.length())throw err("Bad escape"); char e=s.charAt(p++); switch(e){case '"'->b.append('"');case '\\'->b.append('\\');case '/'->b.append('/');case 'b'->b.append('\b');case 'f'->b.append('\f');case 'n'->b.append('\n');case 'r'->b.append('\r');case 't'->b.append('\t');case 'u'->{int cp=Integer.parseInt(s.substring(p,p+4),16);p+=4;b.append((char)cp);}default->throw err("Bad escape");}} throw err("Unterminated string");}
        private Number number(){int st=p; if(s.charAt(p)=='-')p++; while(p<s.length()&&Character.isDigit(s.charAt(p)))p++; if(p<s.length()&&s.charAt(p)=='.'){p++;while(p<s.length()&&Character.isDigit(s.charAt(p)))p++;} if(p<s.length()&&(s.charAt(p)=='e'||s.charAt(p)=='E')){p++;if(p<s.length()&&(s.charAt(p)=='+'||s.charAt(p)=='-'))p++;while(p<s.length()&&Character.isDigit(s.charAt(p)))p++;} String n=s.substring(st,p); return n.contains(".")||n.contains("e")||n.contains("E")?Double.parseDouble(n):Long.parseLong(n);}
        private boolean ch(char c){if(p<s.length()&&s.charAt(p)==c){p++;return true;}return false;} private void need(char c){ws();if(!ch(c))throw err("Expected '"+c+"'");}
        private IllegalArgumentException err(String m){return new IllegalArgumentException(m+" at char "+p);}

        static String stringify(Object o){StringBuilder b=new StringBuilder();write(b,o,0);return b.toString();}
        private static void write(StringBuilder b,Object o,int ind){
            if(o==null){b.append("null");return;} if(o instanceof String){str(b,(String)o);return;} if(o instanceof Boolean||o instanceof Number){b.append(o);return;}
            if(o instanceof List<?> l){b.append("["); for(int i=0;i<l.size();i++){if(i>0)b.append(",");b.append('\n');pad(b,ind+2);write(b,l.get(i),ind+2);} if(!l.isEmpty()){b.append('\n');pad(b,ind);} b.append("]");return;}
            if(o instanceof Map<?,?> m){b.append("{"); int i=0; for(var e:m.entrySet()){if(i++>0)b.append(",");b.append('\n');pad(b,ind+2);str(b,String.valueOf(e.getKey()));b.append(": ");write(b,e.getValue(),ind+2);} if(!m.isEmpty()){b.append('\n');pad(b,ind);} b.append("}");return;}
            throw new IllegalArgumentException("Unsupported JSON value: "+o.getClass());
        }
        private static void pad(StringBuilder b,int n){b.append(" ".repeat(n));}
        private static void str(StringBuilder b,String s){b.append('"');for(char c:s.toCharArray()){switch(c){case '"'->b.append("\\\"");case '\\'->b.append("\\\\");case '\b'->b.append("\\b");case '\f'->b.append("\\f");case '\n'->b.append("\\n");case '\r'->b.append("\\r");case '\t'->b.append("\\t");default->b.append(c);}}b.append('"');}
    }
}
