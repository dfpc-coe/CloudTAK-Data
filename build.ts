import fs from 'node:fs/promises';
import path from 'node:path';
import { DataPackage, Iconset } from '@tak-ps/node-cot';

const root = import.meta.dirname;
const out = path.resolve(process.argv[2] ?? path.join(root, 'dist'));

await fs.rm(path.join(out, 'iconsets'), { recursive: true, force: true });
await fs.mkdir(path.join(out, 'iconsets'), { recursive: true });

const dirs = (await fs.readdir(path.join(root, 'iconsets'), { withFileTypes: true }))
    .filter((entry) => entry.isDirectory())
    .map((entry) => entry.name)
    .sort();

for (const name of dirs) {
    const dir = path.join(root, 'iconsets', name);

    const xml = await fs.readFile(path.join(dir, 'iconset.xml'));
    const iconset = Iconset.parse(xml);

    const files = (await fs.readdir(dir, { withFileTypes: true, recursive: true }))
        .filter((entry) => entry.isFile() && !entry.name.startsWith('.'))
        .map((entry) => path.relative(dir, path.join(entry.parentPath, entry.name)).split(path.sep).join('/'))
        .filter((file) => file !== 'iconset.xml')
        .sort();

    const listed = new Set<string>();
    for (const icon of iconset.icons()) listed.add(icon.name);

    const present = new Set(files.map((file) => path.posix.basename(file)));

    const errors: string[] = [];
    for (const icon of listed) {
        if (!present.has(icon)) errors.push(`${icon} is listed in iconset.xml but has no file`);
    }
    for (const file of files) {
        if (!listed.has(path.posix.basename(file))) errors.push(`${file} is not listed in iconset.xml`);
    }

    if (errors.length) {
        throw new Error(`iconsets/${name}:\n${errors.map((error) => `  ${error}`).join('\n')}`);
    }

    const pkg = new DataPackage(iconset.uid, iconset.name);

    try {
        await pkg.addFile(xml, { name: 'iconset.xml', path: 'iconset.xml' });

        for (const file of files) {
            await pkg.addFile(await fs.readFile(path.join(dir, file)), {
                name: path.posix.basename(file),
                path: file
            });
        }

        await fs.copyFile(await pkg.finalize(), path.join(out, 'iconsets', `${name}.zip`));
    } finally {
        await pkg.destroy();
    }

    console.log(`ok - iconsets/${name}.zip (${files.length} icons)`);
}
