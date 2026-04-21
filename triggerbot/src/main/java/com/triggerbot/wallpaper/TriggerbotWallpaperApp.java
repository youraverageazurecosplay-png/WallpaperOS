package com.triggerbot.wallpaper;

import java.awt.Color;
import java.awt.Cursor;
import java.awt.DisplayMode;
import java.awt.FlowLayout;
import java.awt.Font;
import java.awt.GradientPaint;
import java.awt.Graphics;
import java.awt.Graphics2D;
import java.awt.GraphicsDevice;
import java.awt.GraphicsEnvironment;
import java.awt.LinearGradientPaint;
import java.awt.MultipleGradientPaint;
import java.awt.RenderingHints;
import java.awt.Toolkit;
import java.awt.Window;
import java.awt.event.ActionEvent;
import java.awt.event.KeyEvent;
import java.awt.geom.Ellipse2D;
import java.awt.geom.GeneralPath;
import java.awt.geom.Point2D;
import java.util.ArrayList;
import java.util.List;
import java.util.Random;
import javax.swing.AbstractAction;
import javax.swing.JComponent;
import javax.swing.JFrame;
import javax.swing.JLabel;
import javax.swing.JPanel;
import javax.swing.KeyStroke;
import javax.swing.SwingUtilities;
import javax.swing.Timer;

public final class TriggerbotWallpaperApp {
    private TriggerbotWallpaperApp() {
    }

    public static void main(String[] args) {
        SwingUtilities.invokeLater(() -> {
            if (GraphicsEnvironment.isHeadless()) {
                System.err.println("Cannot launch the animated wallpaper in a headless environment.");
                return;
            }

            JFrame frame = new JFrame("Triggerbot Animated Wallpaper");
            frame.setDefaultCloseOperation(JFrame.EXIT_ON_CLOSE);
            frame.setUndecorated(true);
            frame.setBackground(Color.BLACK);

            AnimatedWallpaperPanel wallpaperPanel = new AnimatedWallpaperPanel();
            frame.setContentPane(wallpaperPanel);
            installExitShortcut(wallpaperPanel, frame);

            GraphicsDevice screen = GraphicsEnvironment
                .getLocalGraphicsEnvironment()
                .getDefaultScreenDevice();
            DisplayMode mode = screen.getDisplayMode();
            frame.setSize(mode.getWidth(), mode.getHeight());
            frame.setLocationRelativeTo(null);

            try {
                screen.setFullScreenWindow(frame);
            } catch (UnsupportedOperationException ignored) {
                frame.setVisible(true);
            }

            if (!frame.isVisible()) {
                frame.setVisible(true);
            }
        });
    }

    private static void installExitShortcut(JComponent component, Window window) {
        component.getInputMap(JComponent.WHEN_IN_FOCUSED_WINDOW)
            .put(KeyStroke.getKeyStroke(KeyEvent.VK_ESCAPE, 0), "exit");
        component.getActionMap().put("exit", new AbstractAction() {
            @Override
            public void actionPerformed(ActionEvent e) {
                window.dispose();
            }
        });
    }

    static final class AnimatedWallpaperPanel extends JPanel {
        private static final int STAR_COUNT = 170;
        private static final int HILL_LAYERS = 4;
        private static final Font LABEL_FONT = new Font("Dialog", Font.BOLD, 18);

        private final List<Star> stars = new ArrayList<>();
        private final Random random = new Random(7L);
        private final Timer timer;
        private double phase;

        AnimatedWallpaperPanel() {
            setPreferredSize(Toolkit.getDefaultToolkit().getScreenSize());
            setLayout(new FlowLayout(FlowLayout.LEFT, 28, 20));
            setCursor(Cursor.getPredefinedCursor(Cursor.DEFAULT_CURSOR));
            setOpaque(true);

            JLabel hint = new JLabel("Triggerbot animated wallpaper  -  press Esc to close");
            hint.setForeground(new Color(230, 236, 255, 220));
            hint.setFont(LABEL_FONT);
            add(hint);

            seedStars();

            timer = new Timer(16, event -> {
                phase += 0.009;
                repaint();
            });
            timer.start();
        }

        private void seedStars() {
            stars.clear();
            int width = Math.max(getPreferredSize().width, 1280);
            int height = Math.max(getPreferredSize().height, 720);
            for (int i = 0; i < STAR_COUNT; i++) {
                stars.add(new Star(
                    random.nextDouble(width),
                    random.nextDouble(height * 0.72),
                    0.6 + random.nextDouble() * 2.8,
                    0.15 + random.nextDouble() * 0.65,
                    random.nextDouble() * Math.PI * 2.0
                ));
            }
        }

        @Override
        protected void paintComponent(Graphics graphics) {
            super.paintComponent(graphics);
            Graphics2D g2 = (Graphics2D) graphics.create();
            g2.setRenderingHint(RenderingHints.KEY_ANTIALIASING, RenderingHints.VALUE_ANTIALIAS_ON);
            g2.setRenderingHint(RenderingHints.KEY_RENDERING, RenderingHints.VALUE_RENDER_QUALITY);

            int width = getWidth();
            int height = getHeight();

            paintSky(g2, width, height);
            paintStars(g2, width, height);
            paintAurora(g2, width, height);
            paintGlow(g2, width, height);
            paintHills(g2, width, height);

            g2.dispose();
        }

        private void paintSky(Graphics2D g2, int width, int height) {
            LinearGradientPaint sky = new LinearGradientPaint(
                new Point2D.Double(0, 0),
                new Point2D.Double(0, height),
                new float[] {0f, 0.55f, 1f},
                new Color[] {
                    new Color(4, 10, 28),
                    new Color(11, 28, 68),
                    new Color(6, 12, 21)
                }
            );
            g2.setPaint(sky);
            g2.fillRect(0, 0, width, height);
        }

        private void paintStars(Graphics2D g2, int width, int height) {
            for (Star star : stars) {
                double twinkle = 0.45 + (Math.sin(phase * 3.2 + star.offset) + 1.0) * 0.25;
                double x = (star.x + phase * 32.0 * star.speed) % width;
                double y = star.y + Math.sin(phase + star.offset) * 6.0 * star.speed;
                float alpha = (float) Math.min(1.0, twinkle);
                g2.setColor(new Color(235, 244, 255, Math.round(alpha * 255)));
                g2.fill(new Ellipse2D.Double(x, y, star.size, star.size));
            }

            g2.setPaint(new GradientPaint(
                0, 0, new Color(255, 255, 255, 40),
                width, height, new Color(255, 255, 255, 0)
            ));
            g2.drawLine(-40, height / 5, width / 2, height / 2);
        }

        private void paintAurora(Graphics2D g2, int width, int height) {
            for (int i = 0; i < 3; i++) {
                double ribbonPhase = phase * (0.85 + i * 0.18) + i * 1.4;
                GeneralPath path = new GeneralPath();
                path.moveTo(0, height * 0.16 + i * 45);

                for (int x = 0; x <= width + 30; x += 24) {
                    double curve = Math.sin((x * 0.0065) + ribbonPhase) * (36 + i * 12);
                    double fold = Math.cos((x * 0.003) - ribbonPhase * 1.8) * 18;
                    double y = height * (0.14 + i * 0.065) + curve + fold;
                    path.lineTo(x, y);
                }

                for (int x = width + 30; x >= 0; x -= 24) {
                    double curve = Math.sin((x * 0.0065) + ribbonPhase + 0.6) * (78 + i * 16);
                    double fold = Math.cos((x * 0.003) - ribbonPhase) * 30;
                    double y = height * (0.3 + i * 0.07) + curve + fold;
                    path.lineTo(x, y);
                }
                path.closePath();

                Color top = switch (i) {
                    case 0 -> new Color(80, 255, 210, 105);
                    case 1 -> new Color(90, 170, 255, 92);
                    default -> new Color(180, 120, 255, 82);
                };
                Color bottom = new Color(0, 0, 0, 0);
                LinearGradientPaint fill = new LinearGradientPaint(
                    new Point2D.Double(0, height * 0.08),
                    new Point2D.Double(0, height * 0.55),
                    new float[] {0f, 0.45f, 1f},
                    new Color[] {top, new Color(top.getRed(), top.getGreen(), top.getBlue(), 35), bottom},
                    MultipleGradientPaint.CycleMethod.NO_CYCLE
                );
                g2.setPaint(fill);
                g2.fill(path);
            }
        }

        private void paintGlow(Graphics2D g2, int width, int height) {
            int orbX = (int) (width * 0.78);
            int orbY = (int) (height * 0.2);
            float radius = Math.max(width, height) * 0.18f;
            Point2D center = new Point2D.Float(orbX, orbY);
            float[] dist = {0f, 0.25f, 1f};
            Color[] colors = {
                new Color(191, 240, 255, 115),
                new Color(88, 220, 255, 46),
                new Color(0, 0, 0, 0)
            };

            g2.setPaint(new java.awt.RadialGradientPaint(center, radius, dist, colors));
            g2.fillOval((int) (orbX - radius), (int) (orbY - radius), (int) (radius * 2), (int) (radius * 2));
        }

        private void paintHills(Graphics2D g2, int width, int height) {
            for (int layer = 0; layer < HILL_LAYERS; layer++) {
                double baseY = height * (0.68 + layer * 0.08);
                double amplitude = 24 + layer * 22;
                double speed = 0.36 + layer * 0.11;
                GeneralPath hill = new GeneralPath();
                hill.moveTo(0, height);
                hill.lineTo(0, baseY);

                for (int x = 0; x <= width + 40; x += 18) {
                    double y = baseY
                        + Math.sin((x * 0.007) + phase * speed + layer) * amplitude
                        + Math.cos((x * 0.0024) - phase * speed * 0.7) * amplitude * 0.35;
                    hill.lineTo(x, y);
                }

                hill.lineTo(width, height);
                hill.closePath();

                Color fill = switch (layer) {
                    case 0 -> new Color(8, 24, 40, 210);
                    case 1 -> new Color(10, 33, 52, 225);
                    case 2 -> new Color(11, 42, 63, 240);
                    default -> new Color(9, 18, 29);
                };

                g2.setColor(fill);
                g2.fill(hill);
            }
        }

        private record Star(double x, double y, double size, double speed, double offset) {
        }
    }
}
