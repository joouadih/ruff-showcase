import fs from 'fs';
import path from 'path';
import { v4 as uuidv4 } from 'uuid';

export function storeImage(base64: string, uploadDir = 'public/uploads'): string {
  if (!base64) {
    throw new Error('No image data provided');
  }

  // Ensure upload dir exists
  const absoluteUploadDir = path.join(process.cwd(), uploadDir);
  if (!fs.existsSync(absoluteUploadDir)) {
    fs.mkdirSync(absoluteUploadDir, { recursive: true });
  }

  // Extract base64 data
  const matches = base64.match(/^data:(image\/\w+);base64,(.+)$/);
  if (!matches) {
    throw new Error('Invalid base64 image format');
  }

  const mimeType = matches[1]; // e.g. image/png
  const ext = mimeType.split('/')[1];
  const data = matches[2];
  const buffer = Buffer.from(data, 'base64');

  // Create unique filename
  const filename = `${uuidv4()}.${ext}`;
  const filePath = path.join(absoluteUploadDir, filename);

  // Save file
  fs.writeFileSync(filePath, buffer);

  // Return public URL (you serve /public statically in app.ts)
  return `/uploads/${filename}`;
}
