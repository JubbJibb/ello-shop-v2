# Background Image Setup Instructions

## How to Add a Background Image

### Simple Setup (Recommended)
Just place your background image in one of these locations:

**Option 1: Public Folder (Easiest)**
- Place your image at: `public/background.jpg` or `public/background.png`
- The application will automatically detect and use it!

**Option 2: Assets Folder**
- Place your image at: `app/assets/images/background.jpg` or `app/assets/images/background.png`
- After placing, restart your Rails server
- The image will be processed by the asset pipeline

### Current Configuration
The background image is automatically configured in `app/assets/stylesheets/application.tailwind.css`. The CSS will try to load the image from multiple locations, so you just need to place it in one of the folders above.

### Image Specifications
- **Format**: JPG or PNG (JPG recommended for smaller file size)
- **Recommended Size**: 1920x1080px or larger
- **Aspect Ratio**: 16:9 or similar wide format
- **File Size**: Keep under 500KB for best performance (compress if needed)
- **Style**: Works best with subtle, light images that don't interfere with text readability

### Customization Options

#### Change Image Opacity
Edit the rgba values in the gradient overlay:
- Current: `rgba(245, 240, 232, 0.85)` - 85% opacity overlay
- Lower opacity (more visible): `rgba(245, 240, 232, 0.7)` - 70% opacity
- Higher opacity (less visible): `rgba(245, 240, 232, 0.9)` - 90% opacity

#### Change Background Position
Edit `background-position` in CSS:
- `center` - Centers the image
- `top` - Aligns to top
- `bottom` - Aligns to bottom
- `left` - Aligns to left
- `right` - Aligns to right

#### Disable Fixed Attachment (for mobile)
Change `background-attachment: fixed;` to `background-attachment: scroll;` for better mobile performance.

### Fallback
If no background image is found, the application will automatically use a warm brown/beige gradient that matches your brand colors.
