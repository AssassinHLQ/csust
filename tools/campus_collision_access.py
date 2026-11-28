"""Build scan-outline guards in campus world space.

Inputs are downward ray samples of the actual collision candidate, with 0.5 m
spacing and origin (-288,-564). Missing samples stay missing. Guards add only
vertical faces along supported terrain.
"""
import argparse
import json
from pathlib import Path

import numpy as np
from scipy import ndimage


def guards(top):
    supported = np.isfinite(top)
    # Do not erect tiny cages around narrow sampling pinholes. Test the void
    # at 0.25 m resolution against the real 0.30 m capsule radius; substantial
    # interior holes and all exterior missing regions keep their guards.
    missing, count = ndimage.label(~supported)
    fine_void = np.repeat(np.repeat(~supported, 2, 0), 2, 1)
    fine_labels = np.repeat(np.repeat(missing, 2, 0), 2, 1)
    radius = ndimage.maximum(ndimage.distance_transform_edt(fine_void) * .25,
                              labels=fine_labels, index=np.arange(count + 1))
    narrow = radius < .3
    exterior = np.unique(np.r_[missing[0], missing[-1], missing[:, 0], missing[:, -1]])
    narrow[exterior] = False
    narrow[0] = False
    supported |= narrow[missing]
    # Samples become cells centred at their world positions.
    faces, edges = [], []
    padded = np.pad(supported, 1)
    for dx, dz in [(1, 0), (-1, 0), (0, 1), (0, -1)]:
        border = supported & ~padded[1 + dz:1 + dz + top.shape[0], 1 + dx:1 + dx + top.shape[1]]
        iz, ix = np.where(border)
        for z, x in zip(iz, ix):
            cx, cz = -288 + x * .5, -564 + z * .5
            y = float(top[z, x]) if np.isfinite(top[z, x]) else 0.
            a = np.array([cx + dx * .25 - dz * .25, cz + dz * .25 + dx * .25])
            b = np.array([cx + dx * .25 + dz * .25, cz + dz * .25 - dx * .25])
            a = np.clip(a, [-287.8, -558.4], [287.8, -75.])
            b = np.clip(b, [-287.8, -558.4], [287.8, -75.])
            if np.linalg.norm(a - b) < 1e-7:
                continue
            lo, hi = y - .5, y + 1.1
            aa, bb = [a[0], lo, a[1]], [b[0], lo, b[1]]
            cc, dd = [b[0], hi, b[1]], [a[0], hi, a[1]]
            faces.extend([[aa, bb, cc], [aa, cc, dd]])
            edges.append({'a': a.tolist(), 'b': b.tolist(), 'surface_y': y, 'outward': [dx, dz]})
    return np.array(faces, dtype='<f4'), edges


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--top', required=True, type=Path)
    parser.add_argument('--out', required=True, type=Path)
    parser.add_argument('--support-mask', type=Path)
    parser.add_argument('--surface', type=Path)
    args = parser.parse_args()
    if args.out.exists():
        raise FileExistsError(args.out)
    top = np.fromfile(args.top, dtype='<f4').reshape(979, 1153)
    boundary_top = top
    if args.support_mask or args.surface:
        if not (args.support_mask and args.surface):
            parser.error('--support-mask and --surface must be supplied together')
        support = np.fromfile(args.support_mask, dtype='u1').reshape(979, 1153).astype(bool)
        surface = np.fromfile(args.surface, dtype='<f4').reshape(979, 1153)
        boundary_top = np.where(support, surface, np.nan)
    boundary, edges = guards(boundary_top)
    args.out.mkdir(parents=True)
    boundary.tofile(args.out / 'ScanBoundary.faces.f32')
    report = {'grid_m': .5, 'grid_origin_xz': [-288, -564],
              'boundary_triangles': len(boundary),
              'guard_below_surface_m': .5, 'guard_above_surface_m': 1.1,
              'edges': edges,
              'support': 'measured ground cells; narrow interior sampling holes have no cages; missing columns are not filled' if args.support_mask else 'native ray hits; missing columns are not filled'}
    (args.out / 'access.json').write_text(json.dumps(report, indent=2), encoding='utf-8')
    print(json.dumps({k: v for k, v in report.items() if k != 'edges'}, indent=2))


if __name__ == '__main__':
    main()
