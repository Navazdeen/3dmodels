// Curves for the aari pattern scale. All functions return point lists in mm.

// --- graduated curve: curvature grows exponentially with arc length ---
// k(s) = k0 * (k1/k0)^(s/len); heading(s) = h0 + integral of k (closed form).
function _lam(len, k0, k1) = len / ln(k1 / k0);
function grad_heading(s, len = 225, k0 = 0.0005, k1 = 0.04, h0 = -8) =
    h0 + k0 * _lam(len, k0, k1) * (exp(s / _lam(len, k0, k1)) - 1) * 180 / PI;

// open polyline starting at the origin, heading h0 (deg), n segments
function grad_curve(len = 225, k0 = 0.0005, k1 = 0.04, h0 = -8, n = 200) =
    let(ds = len / n)
    [for (i = 0, p = [0, 0]; i <= n;
          p = p + ds * [cos(grad_heading((i + 0.5) * ds, len, k0, k1, h0)),
                        sin(grad_heading((i + 0.5) * ds, len, k0, k1, h0))],
          i = i + 1) p];

// numbered marks every `step` mm of arc length: [x, y, heading, number]
function grad_marks(len = 225, step = 15, k0 = 0.0005, k1 = 0.04, h0 = -8, n = 200) =
    let(c = grad_curve(len, k0, k1, h0, n), ds = len / n)
    [for (j = [1 : floor((len - 1e-6) / step)])
        let(s = j * step, i = floor(s / ds), f = s / ds - i,
            p = c[i] + f * (c[min(i + 1, n)] - c[i]))
        [p[0], p[1], grad_heading(s, len, k0, k1, h0), j]];

// --- motifs (closed outlines) ---
function _cubic(a, b, c, d, t) =
    pow(1 - t, 3) * a + 3 * pow(1 - t, 2) * t * b + 3 * (1 - t) * pow(t, 2) * c + pow(t, 3) * d;
function _quad(a, b, c, t) = pow(1 - t, 2) * a + 2 * (1 - t) * t * b + pow(t, 2) * c;
function _span(P) = max([for (a = P) for (b = P) norm(a - b)]);
function _fit(P, L) = let(k = L / _span(P)) [for (p = P) k * p];

// mango / paisley: body with a curled tail (from the approved sketch path)
function mango(L = 25, n = 20) =
    // tail widened (final review) so a 2 mm chalk/pencil tip loses ~1.4 mm of it, not 2.6
    let(S = [[[0, 60], [0, 10], [70, -5], [85, 35]],
             [[85, 35], [95, 65], [65, 90], [38, 88]],
             [[38, 88], [24, 90], [24, 100], [28, 112]],
             [[28, 112], [2, 104], [-4, 82], [0, 60]]],
        P = [for (s = S) for (i = [0 : n - 1]) let(q = _cubic(s[0], s[1], s[2], s[3], i / n)) [q[0], -q[1]]])
    _fit(P, L);

// leaf: two mirrored quadratic arcs, tip to tip along x, centred on the origin
function leaf(L = 16, n = 24) =
    let(a = [-L / 2, 0], b = [L / 2, 0], up = [0, 0.4 * L], dn = [0, -0.4 * L])
    concat([for (i = [0 : n - 1]) _quad(a, dn, b, i / n)],
           [for (i = [0 : n - 1]) _quad(b, up, a, i / n)]);

// petal: a leaf from the origin out along +y (for the divider wheel)
function petal(L = 20, n = 24) = [for (p = leaf(L, n)) [-p[1], p[0] + L / 2]];

// --- wave edge: open polyline along +y, amplitude amp about x = 0 ---
function wave(h = 64, lambda = 8, amp = 2, per = 16) =
    [for (i = [0 : round(h / lambda * per)]) let(y = i * lambda / per) [amp * cos(360 * y / lambda), y]];
