# Piano synthesis model

## Key parameters
Depending on the selected piano key, the following key parameters
are defined:

| Variable | Description | Unit |
|---|---|---|
| $f$ | Fundamental frequency | Hz |
| $\mu$ | Linear mass density of the string | kg/m |
| $d$ | String diameter | m |

Source of string parameters: TBD.

Note: The string diameter $d$ is currently defined but not used
in the mathematical model.

## Derived string properties

### String length

The length of the selected string is estimated using the C4
reference string, assuming a constant wave propagation speed:

$$
L = \frac{L_{\mathrm{ref}} f_{\mathrm{ref}}}{f}
$$

Source of reference string length: TBD.

### String tension

The string tension is derived from the fundamental frequency:

$$
T = \mu(2Lf)^2
$$

### Wave propagation speed

$$
c = \sqrt{\frac{T}{\mu}}
$$

### Angular frequency

$$
\omega = 2\pi f
$$

Note: The variable $\omega$ is currently defined but not used
in the implementation.

## Hammer parameters

The hammer strike is approximated as an instantaneous impulse
with magnitude $J$:

$$
J = \int F(t)\,dt
$$

The hammer impact position along the string is:

$$
x_h = \frac{L}{7}
$$

The chosen impulse magnitude is $J = 0.01$ Ns.

Justification of parameter values: TBD.

## Harmonic synthesis

The displacement of the string is modelled using the superposition
of $N$ individual harmonics. The current model uses $N = 15$.

### Spatial shape

The spatial shape of harmonic $n$ follows from the standing wave
solution:

$$
s_n(x) = \sin\left(\frac{n\pi x}{L}\right)
$$

### Temporal oscillation

The angular frequency of harmonic $n$ is:

$$
\omega_n = \frac{n\pi c}{L}
$$

Each harmonic is modelled as an undamped harmonic oscillator:

$$
q_n''(t) + \omega_n^2 q_n(t) = 0
$$

The general solution is:

$$
q_n(t) = C_n\cos(\omega_n t) + D_n\sin(\omega_n t)
$$

The coefficients $C_n$ and $D_n$ are determined by the initial
displacement and velocity of the harmonic.

Since the string is initially at rest in its equilibrium position
before the strike, its initial displacement is zero:

$$
C_n = 0
$$

The coefficient resulting from the hammer impulse is:

$$
D_n = \frac{2J}{\mu L\omega_n}
\sin\left(\frac{n\pi x_h}{L}\right)
$$

Here, the spatial sine factor accounts for the influence of the
hammer position on the excitation of each harmonic.

### Superposition

The displacement of each harmonic is calculated by multiplying
its spatial shape by its temporal oscillation:

$$
u_n(x,t) = q_n(t)s_n(x)
$$

The total string displacement is obtained by adding the individual
harmonics:

$$
u(x,t) = \sum_{n=1}^{N}
\left[C_n\cos(\omega_n t) + D_n\sin(\omega_n t)\right]
\sin\left(\frac{n\pi x}{L}\right)
$$

## Damping

The current model applies uniform exponential damping:

$$
u_{\mathrm{damped}}(x,t) = u(x,t)e^{-\alpha t}
$$

The current damping constant is $\alpha = 2$ s$^{-1}$.

This applies the same decay rate to all harmonics. The model
does not yet account for frequency-dependent damping.

Justification of the chosen damping constant: TBD.