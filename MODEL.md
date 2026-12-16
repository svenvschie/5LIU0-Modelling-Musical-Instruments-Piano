# Piano synthesis model

## Key parameters

Depending on the selected piano key, the following parameters
are defined:

| Parameter | Value | Unit |
|---|---|---|
| Fundamental frequency $f$ | Key-dependent | Hz |
| Linear mass density $\mu$ | Key-dependent | kg/m |
| String diameter $d$ | Key-dependent | m |

Source and justification of string parameters: TBD.

Note: The string diameter $d$ is currently defined but not used
in the mathematical model.

## Derived string properties

### String length

The length of the selected string is estimated using the C4
reference string, assuming a constant wave propagation speed:

$$
L = \frac{L_{\mathrm{ref}} f_{\mathrm{ref}}}{f}
$$

The reference string has the following properties:

| Parameter | Value | Unit |
|---|---|---|
| Reference string length $L_{\mathrm{ref}}$ | 0.665 | m |
| Reference frequency $f_{\mathrm{ref}}$ | 261.63 | Hz |

Source of reference string properties: TBD.

Justification of the constant propagation speed assumption: TBD.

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

Note: The variable $\omega$ is currently defined but not directly
used in the implementation.

## Simulation parameters

The string animation and audio signal are calculated separately.

The string animation uses a spatial and temporal grid to
represent the displacement of the string over time.

| Parameter | Value | Unit |
|---|---|---|
| Spatial step $\Delta x$ | 0.0001 | m |
| Time step $\Delta t$ | 0.0001 | s |
| Animation duration | 0.01 | s |

The audio signal uses a separate time vector with a sampling
frequency of 44.1 kHz:

$$
\Delta t_{\mathrm{audio}} = \frac{1}{F_s}
$$

| Parameter | Value | Unit |
|---|---|---|
| Sampling frequency $F_s$ | 44100 | Hz |
| Audio duration | 3 | s |

Justification of simulation parameter values: TBD.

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

Source and justification of hammer parameters: TBD.

## Harmonic synthesis

The displacement of the string is modelled using the superposition
of $N$ individual harmonics. The current model uses $N = 15$.

Justification of the number of harmonics: TBD.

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

Each harmonic is initially modelled as an undamped harmonic
oscillator:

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

Source and derivation of the hammer impulse coefficient: TBD.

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

## Audio signal

Instead of calculating the displacement of the entire string
for audio playback, the displacement is evaluated at a fixed
observation position:

$$
x_{\mathrm{audio}} = 0.95L
$$

Without damping, the resulting audio signal is:

$$
y(t) = \sum_{n=1}^{N} q_n(t)s_n(x_{\mathrm{audio}})
$$

The string displacement is used as an approximation of the audio
signal. The soundboard is currently not modelled.

Justification of the observation position: TBD.

## Frequency-dependent damping

The original model applied uniform exponential damping to
the entire signal:

$$
y_{\mathrm{damped}}(t) = y(t)e^{-\alpha t}
$$

To account for higher harmonics decaying more rapidly, a quadratic
relationship between angular frequency and decay rate is used:

$$
\sigma = b_1 + b_3\omega^2
$$

Since $\omega_n = n\omega$, the model implements a corresponding
decay rate based on harmonic number:

$$
\alpha_n = \alpha_0 + \beta(n^2-1)
$$

Here, $\alpha_0$ determines the decay rate of the fundamental
harmonic, while $\beta$ controls the frequency dependence.

| Parameter | Value | Unit |
|---|---|---|
| Fundamental decay rate $\alpha_0$ | 2 | 1/s |
| Frequency-dependent damping factor $\beta$ | 0.0625 | 1/s |

Each harmonic is damped individually before superposition:

$$
y(t) = \sum_{n=1}^{N}
q_n(t)s_n(x_{\mathrm{audio}})e^{-\alpha_n t}
$$

When $\beta = 0$, the model reduces to uniform damping.

Damping is currently applied to the audio signal only.
The string animation remains undamped.

Source of the quadratic damping model: TBD.

Justification of damping parameter values: TBD.

## Audio normalization

Before playback, the audio signal is normalized by dividing
it by its maximum absolute amplitude:

$$
y_{\mathrm{normalized}}(t) =
\frac{y(t)}{\max_t |y(t)|}
$$

This scales the audio signal to the range $[-1,1]$ without
changing the relative amplitudes of its harmonics.