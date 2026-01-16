import tkinter as tk
from tkinter import filedialog, messagebox
import shutil
import os
import sys
import glob
from PIL import Image, ImageTk, ImageDraw, ImageFont

# --- HELPER: Resource Path for PyInstaller ---
def resource_path(relative_path):
    """ Get absolute path to resource, works for dev and for PyInstaller """
    try:
        # PyInstaller creates a temp folder and stores path in _MEIPASS
        base_path = sys._MEIPASS
    except Exception:
        base_path = os.path.abspath(".")
    return os.path.join(base_path, relative_path)

def external_file_path(relative_path):
    """ Get absolute path to external files placed alongside the exe/script """
    if getattr(sys, 'frozen', False):
        # Running as compiled exe - files are next to the exe
        base_path = os.path.dirname(sys.executable)
    else:
        # Running as script - files are in current directory
        base_path = os.path.abspath(".")
    return os.path.join(base_path, relative_path)

# --- CONSTANTS ---
INSTALLER_TITLE = "Cài Đặt Việt Hóa Hytale - DL TEAM"
WINDOW_SIZE = "800x500"
BG_IMAGE_PATH = resource_path("installer_bg.png") # Bundled resource
LANG_FILE_SOURCE = resource_path("client.lang") # Bundled resource
LANG_FILE_META = resource_path("meta.lang")
LANG_FILE_SERVER = resource_path("server.lang")
LANG_FILE_WORDLISTS = resource_path("wordlists.lang")
DEFAULT_GAME_PATH_HINT = "Chọn đường dẫn cài đặt game Hytale..."

# Font Style (simulated since we can't bundle fonts easily)
FONT_MAIN = ("Segoe UI", 12)
FONT_BUTTON = ("Segoe UI", 11, "bold")

class HytaleInstallerApp:
    def create_glass_rect(self, x, y, width, height, alpha=100):
        """
        Creates a 'glass' image by cropping the background at (x,y) 
        and overlaying a customized semi-transparent white layer.
        """
        if not self.full_pil_image: return None
        
        # Crop background section
        try:
            cropped = self.full_pil_image.crop((x, y, x + width, y + height))
        except:
            return None # Out of bounds
            
        # Create overlay
        overlay = Image.new("RGBA", cropped.size, (255, 255, 255, alpha))
        
        # Composite
        glass_img = Image.alpha_composite(cropped.convert("RGBA"), overlay)
        
        # Add Border (White)
        draw = ImageDraw.Draw(glass_img)
        draw.rectangle([0, 0, width-1, height-1], outline="white", width=2)
        
        return ImageTk.PhotoImage(glass_img)

    def setup_background(self):
        try:
            self.full_pil_image = Image.open(BG_IMAGE_PATH).resize((800, 500), Image.Resampling.LANCZOS)
            self.bg_image = ImageTk.PhotoImage(self.full_pil_image)
            
            bg_label = tk.Label(self.root, image=self.bg_image)
            bg_label.place(x=0, y=0, relwidth=1, relheight=1)
        except Exception as e:
            messagebox.showerror("Lỗi", f"Không tìm thấy ảnh nền: {e}")
            self.root.configure(bg="#1a1a1a")
            self.full_pil_image = None

    def create_ui(self):
        # Position constants
        CONTROLS_CENTER_X = 560  # Absolute pixel (0.7 * 800)
        CONTROLS_START_Y = 300   # Absolute pixel (0.6 * 500)
        
        # 1. Helper Text Label (Glass Style)
        # BẤM VÀO ĐỂ CHỌN...
        lbl_w, lbl_h = 350, 30
        lbl_x = int(CONTROLS_CENTER_X - lbl_w/2)
        lbl_y = int(CONTROLS_START_Y - 50 - lbl_h/2)
        
        self.img_lbl = self.create_glass_rect(lbl_x, lbl_y, lbl_w, lbl_h, alpha=180) # Darker glass
        
        # We need a Canvas to draw text on top of image easily, or compound label. Label is fine.
        self.helper_label = tk.Label(self.root, text="BẤM VÀO ĐỂ CHỌN ĐƯỜNG DẪN NƠI LƯU GAME", 
                                     image=self.img_lbl, compound="center",
                                     fg="red", font=("Segoe UI", 10, "bold"), bd=0)
        self.helper_label.place(x=lbl_x, y=lbl_y, width=lbl_w, height=lbl_h)


        # 2. Path Entry Box (Glass Style)
        entry_w, entry_h = 350, 40
        entry_x = int(CONTROLS_CENTER_X - entry_w/2)
        entry_y = int(CONTROLS_START_Y - entry_h/2)
        
        self.img_entry = self.create_glass_rect(entry_x, entry_y, entry_w, entry_h, alpha=200) # Lighter glass
        
        self.entry_btn = tk.Label(self.root, textvariable=self.path_var,
                                  image=self.img_entry, compound="center",
                                  fg="black", font=("Segoe UI", 10), bd=0, cursor="hand2")
        self.entry_btn.place(x=entry_x, y=entry_y, width=entry_w, height=entry_h)
        self.entry_btn.bind("<Button-1>", self.browse_folder)


        # 3. Install Button (Glass Style)
        btn_w, btn_h = 350, 50
        btn_x = int(CONTROLS_CENTER_X - btn_w/2)
        btn_y = int(CONTROLS_START_Y + 75 - btn_h/2)
        
        # Install button should look more clickable, maybe different alpha
        self.img_btn = self.create_glass_rect(btn_x, btn_y, btn_w, btn_h, alpha=150)
        
        self.install_btn = tk.Button(self.root, text="CÀI ĐẶT", command=self.run_install,
                                     image=self.img_btn, compound="center",
                                     fg="red", font=("Segoe UI", 14, "bold"),
                                     bd=0, relief="flat", cursor="hand2", activeforeground="white")
        # Tkinter button image handling is tricky with active states, but simple image works.
        # Ideally Label with bind is better for custom look, but Button handles click animation logic.
        self.install_btn.place(x=btn_x, y=btn_y, width=btn_w, height=btn_h)

        self.status_label = tk.Label(self.root, text="", bg="black", fg="white")
        self.status_label.place(relx=0.5, rely=0.95, anchor="center")

    def __init__(self, root):
        self.root = root
        self.root.title(INSTALLER_TITLE)
        self.root.geometry(WINDOW_SIZE)
        self.root.resizable(False, False)

        # Background Image
        self.bg_image = None
        self.full_pil_image = None
        self.setup_background()
        
        self.path_var = tk.StringVar(value=DEFAULT_GAME_PATH_HINT)
        
        self.create_ui()


    def browse_folder(self, event=None):
        folder_selected = filedialog.askdirectory(title="Chọn thư mục chứa game Hytale")
        if folder_selected:
            self.path_var.set(folder_selected)

    def find_client_folder(self, base_path):
        lang_dir = os.path.join(base_path, "Client", "Data", "Shared", "Language", "en-US")
        if os.path.exists(lang_dir):
            return base_path
        
        for root, dirs, files in os.walk(base_path):
            depth = root.replace(base_path, '').count(os.sep)
            if depth > 5:
                dirs[:] = [] 
                continue
                
            if "Client" in dirs:
                potential_path = root
                lang_dir = os.path.join(potential_path, "Client", "Data", "Shared", "Language", "en-US")
                if os.path.exists(lang_dir):
                    return potential_path
        
        return None

    def run_install(self):
        game_path = self.path_var.get()
        
        if game_path == DEFAULT_GAME_PATH_HINT or not os.path.exists(game_path):
            messagebox.showwarning("Cảnh Báo", "Vui lòng chọn đường dẫn game hợp lệ!")
            return
        self.status_label.config(text="Đang tìm kiếm thư mục game...")
        self.root.update()
        
        found_game_path = self.find_client_folder(game_path)
        
        if not found_game_path:
            messagebox.showerror("Lỗi", "Không tìm thấy cấu trúc thư mục game hợp lệ!\n\nĐã tìm kiếm trong thư mục bạn chọn nhưng không tìm thấy folder 'Client' với cấu trúc game đúng.\n\nHãy đảm bảo bạn chọn thư mục chứa game Hytale.")
            self.status_label.config(text="")
            return
        
        game_path = found_game_path
        self.status_label.config(text=f"Đã tìm thấy: {game_path}")
        self.root.update()
        
        target_lang_dir = os.path.join(game_path, "Client", "Data", "Shared", "Language", "en-US")
        target_font_dir = os.path.join(game_path, "Client", "Data", "Shared", "Comp")

        src_file = LANG_FILE_SOURCE
        if not os.path.exists(src_file):
             messagebox.showerror("Lỗi", f"Không tìm thấy file nguồn '{src_file}' trong cùng thư mục với installer!")
             return

        try:
            dest_file = os.path.join(target_lang_dir, "client.lang")
            shutil.copy2(src_file, dest_file)
            print(f"Copied to {dest_file}")
            
            # Copy other language files
            for src_lang_path, dest_name in [
                (LANG_FILE_META, "meta.lang"),
                (LANG_FILE_SERVER, "server.lang"),
                (LANG_FILE_WORDLISTS, "wordlists.lang")
            ]:
                if os.path.exists(src_lang_path):
                     try:
                         dest_lang = os.path.join(target_lang_dir, dest_name)
                         shutil.copy2(src_lang_path, dest_lang)
                         print(f"Copied {dest_name}")
                     except Exception as e:
                         print(f"Failed to copy {dest_name}: {e}")
                else:
                    print(f"Warning: {dest_name} not found in installer bundle")
        except Exception as e:
            messagebox.showerror("Lỗi", f"Không thể copy file ngôn ngữ:\n{e}")
            return
        
        # 2. Delete Font Cache
        # 3. Install Font Atlases (Generated by User) and Custom Fonts
        # Get the bundled resources directory (for PyInstaller) or current dir (for dev)
        try:
            bundled_dir = sys._MEIPASS
        except Exception:
            bundled_dir = os.path.abspath(".")
        
        installer_font_atlases = glob.glob(os.path.join(bundled_dir, "*.png")) + glob.glob(os.path.join(bundled_dir, "*.json"))
        target_font_dir_fonts = os.path.join(game_path, "Client", "Data", "Shared", "Fonts")
        
        atlases_installed = 0
        for f in installer_font_atlases:
            basename = os.path.basename(f)
            # Include NunitoSans, Lexend, NotoMono font files
            if "NunitoSans" in basename or "Lexend" in basename or "NotoMono" in basename:
                 try:
                     shutil.copy2(f, os.path.join(target_font_dir_fonts, basename))
                     atlases_installed += 1
                 except Exception as e:
                     print(f"Failed to copy atlas {basename}: {e}")

        # Also copy .ttf files if present
        installer_fonts_ttf = glob.glob(os.path.join(bundled_dir, "*.ttf"))
        ttf_installed = 0
        if installer_fonts_ttf:
            if not os.path.exists(target_font_dir_fonts):
                 print(f"Font dir not found: {target_font_dir_fonts}")
            else:
                try:
                    for font_file in installer_fonts_ttf:
                        basename = os.path.basename(font_file)
                        shutil.copy2(font_file, os.path.join(target_font_dir_fonts, basename))
                        ttf_installed += 1
                except Exception as e:
                    print(f"Failed to copy ttf: {e}")
                    
        if atlases_installed > 0:
            print(f"Installed {atlases_installed} pre-generated font atlas files.")
        else:
            # Fallback: Delete old cache to force regen if we didn't provide new ones
            try:
                files_to_delete = glob.glob(os.path.join(target_font_dir, "font_atlas_NunitoSans-*.*")) # This targeted Comp
                # Also check Fonts dir just in case
                files_to_delete += glob.glob(os.path.join(target_font_dir_fonts, "font_atlas_NunitoSans-*.*"))
                
                deleted_count = 0
                for f in files_to_delete:
                    if f.endswith(".png") or f.endswith(".json"):
                        os.remove(f)
                        deleted_count += 1
                if deleted_count > 0:
                    print(f"Deleted {deleted_count} old font cache files (Fallback mode).")
            except Exception as e:
                 print(f"Warning: Could not clear font cache: {e}")

        # 4. Replace Splash Screen
        splash_source = os.path.join(bundled_dir, "Splashscreen.png")
        if os.path.exists(splash_source):
            target_splash_dir = os.path.join(game_path, "Client", "Data", "Game")
            if not os.path.exists(target_splash_dir):
                 # Try to create it if it somehow doesn't exist but parent does? 
                 # Unlikely if validation passed, but safely skip if not found
                 print(f"Skipping splash screen: {target_splash_dir} not found")
            else:
                try:
                    dest_splash = os.path.join(target_splash_dir, "Splashscreen.png")
                    shutil.copy2(splash_source, dest_splash)
                    print(f"Replaced splash screen at {dest_splash}")
                except Exception as e:
                    print(f"Failed to replace splash screen: {e}")
                    # Non-fatal error, don't nag user
        else:
            print("No custom Splashscreen.png found in installer folder, skipping.")



        msg = "Cài đặt Việt Hóa hoàn tất!\n\n1. Đã cập nhật ngôn ngữ Tiếng Việt."
        
        if atlases_installed > 0:
             msg += f"\n2. Đã cài đặt {atlases_installed} file font hỗ trợ Tiếng Việt (Pre-generated)."
        elif deleted_count > 0:
             msg += "\n2. Đã làm mới font cache (Auto-regen)."

        if installer_fonts_ttf: # Use the variable from previous block
             msg += f"\n3. Đã cài đặt {ttf_installed} font tùy chỉnh."
        
        # Check if splash screen was copied (naive check)
        if os.path.exists("Splashscreen.png"):
             msg += "\n4. Đã thay đổi hình nền khởi động (Splash Screen)."


        
        msg += "\n\nChúc bạn chơi game vui vẻ!"
        messagebox.showinfo("Thành Công", msg)
        self.root.quit()

if __name__ == "__main__":
    if getattr(sys, 'frozen', False):
        os.chdir(os.path.dirname(sys.executable))
    
    app_root = tk.Tk()
    
    # Check dependencies (Pillow is external)
    try:
        import PIL
    except ImportError:
        messagebox.showerror("Thiếu Thư Viện", "Installer này cần thư viện Pillow.\nChạy 'pip install pillow' để dùng.")
        app_root.destroy()
        exit()

    app = HytaleInstallerApp(app_root)
    app_root.mainloop()
