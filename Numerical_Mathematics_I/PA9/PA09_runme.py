# Python program to read and perform Fourier Transform on an image using Matplotlib and Numpy

# Importing necessary modules
import matplotlib.image as mpimg
import matplotlib.pyplot as plt
import numpy as np
import numpy.fft as nf
import os



# Definition FFT (1D Fast Fourier Transform)

def FFT_rek(f):
    # Für Rekursion
    # Größtensteils wie die FFT-Funktion
    n = len(f)
    if n == 1:
        # Deckt den Base-case ab
        return np.array(f)
    else:
        # Algorithmus aus der Vorlesung
        M = n//2
        omega_n = np.exp(-2 * 1j * np.pi / n)
        z = np.zeros(n, dtype=complex)
        # Für gerade Indize
        for l in range(0, M):
            z_l = f[l] + f[l+M]
            z[l] = z_l
        # Für ungerade Indize
        for l in range(0, M):
            z_l = (f[l] - f[l+M])*omega_n**(l)
            z[l+M] = z_l
        # Rekursiver Aufruf
        values_even = FFT_rek(z[:M])
        values_odd = FFT_rek(z[M:])
    # Abwechselndes zusammensetzen für Rückgabe
    for l in range(M):
        z[2*l] = values_even[l]
        z[2*l + 1] = values_odd[l]
    return np.array(z)

def FFT(f):
    n = len(f)
    if n == 1:
        # Deckt den Base-Case
        return np.array(f)
    else:
        # Algorithmus aus der Vorlesung
        M = n//2
        omega_n = np.exp(-2 * 1j * np.pi / n)
        z = np.zeros(n, dtype=complex)
        # Für gerade Indize
        for l in range(0, M):
            z_l = f[l] + f[l+M]
            z[l] = z_l
        # Für ungerade Indize
        for l in range(0, M):
            z_l = (f[l] - f[l+M])*omega_n**(l)
            z[l+M] = z_l
        # Rekursiver Aufruf
        values_even = FFT_rek(z[:M])
        values_odd = FFT_rek(z[M:])
    # Abwechselndes zusammensetzen für Rückgabe
    for l in range(M):
        z[2*l] = values_even[l]
        z[2*l + 1] = values_odd[l]
    # Hier wird dir Rückgabe durch n geteilt für die diskreten Fourier-Koeffizienten, 
    # ohne das n bräucht man FFT_rek nicht, bzw man hätte das teilen auch in fft2 machen können
    return np.array(z) / n



# Definition of FFT2 (2D Fast Fourier Transform)

def fft2(f):
    rows, cols = f.shape
    # Wendet die FFT spaltenweise auf f an und speichert das Ergebnis in der neuen Matrix FFT_cols
    FFT_cols = np.zeros((rows, cols), dtype=complex)
    for col in range(cols):
        FFT_cols[:,col] = FFT(f[:,col])
    # Wendet die FFT zeilenweise auf die Matrix FFT_cols an
    FFT_rows = np.zeros((rows, cols), dtype=complex)   
    for row in range(rows):
        FFT_rows[row,:] = FFT(FFT_cols[row,:])
    # Gibt die 2D-FFT zurück
    return FFT_rows


###########################################################################################################
 
# RUNME


# Read the image
# Load the original image B1 from the same folder as the script
current_dir = os.path.dirname(os.path.abspath(__file__))
image_path = os.path.join(current_dir, 'PA09_waves.jpg')
imageB1_int = mpimg.imread(image_path)
#imageB1_int = mpimg.imread('PA11_waves.jpg')

# Save image as a matrix
imageB1 = np.float64(imageB1_int)

# Perform a "2D Fast Fourier Transform (FFT) on the image
fourier = nf.fft2(imageB1)

# Separate Fourier transform into amplitude and phase
amplitude_B1 = np.absolute(fourier)
phase_B1 = np.angle(fourier)

# Show the original image
plt.figure(figsize=(15,10))
plt.subplot(1, 3, 1)
plt.title('Original Image B1')
plt.imshow(imageB1, cmap='gray', vmin=0, vmax=256)

# Display the amplitude of the Fourier Transform
cmin = np.min(amplitude_B1)
cmax = np.max(amplitude_B1)
plt.subplot(1, 3, 2)
plt.title('Amplitude of Fourier Transform F(B1)')
plt.imshow(np.absolute(nf.fftshift(fourier)), cmap='gray', vmin=cmin, vmax=cmax)

# Display the phase of the Fourier Transform
dmin = np.min(phase_B1)
dmax = np.max(phase_B1)
plt.subplot(1, 3, 3)
plt.title('Phase of Fourier Transform F(B1)')
plt.imshow(np.angle(nf.fftshift(fourier)), cmap='gray', vmin=dmin, vmax=dmax)
plt.show()

# Filtering the spectrum to keep only the largest and second-largest amplitudes
M1 = np.max(amplitude_B1)
M2 = np.max(amplitude_B1[amplitude_B1 < M1])
M3 = np.max(amplitude_B1[amplitude_B1 < M2])

amplitude_B2 = amplitude_B1
amplitude_B2[amplitude_B2 < (1 - 1e-15) * M2] = 0  # Set all small amplitudes to 0

# Transform the filtered Fourier transform back to the spatial domain to create image B2
imageB2 = nf.ifft2(np.multiply(amplitude_B2, np.exp(phase_B1 * 1j)))

# Discard noise in the imaginary part
if np.max(imageB2.imag) < 1e-12:
    imageB2 = imageB2.real

# Display B2 and its Fourier Transform
plt.figure(figsize=(15, 10))
plt.subplot(1, 3, 1)
plt.imshow(imageB2, cmap='gray', vmin=0, vmax=256)
plt.title('Image B2 (Filtered from B1)')

plt.subplot(1, 3, 2)
plt.imshow(nf.fftshift(amplitude_B2), cmap='gray', vmin=cmin, vmax=cmax)
plt.title('Amplitude of Fourier Transform F(B2)')

plt.subplot(1, 3, 3)
plt.imshow(nf.fftshift(phase_B1), cmap='gray', vmin=dmin, vmax=dmax)
# F(B1) and F(B2) have the same phase
plt.title('Phase of Fourier Transform F(B2)')
plt.show()

# Further filtering based on the third largest amplitude
amplitude_B3 = np.absolute(fourier)
amplitude_B3[amplitude_B3 < (1 - 1e-15) * M3] = 0  # Set all small amplitudes to 0
amplitude_B3[(amplitude_B3 > (1 + 1e-15) * M3) & (amplitude_B3 != M1)] = 0

imageB3 = nf.ifft2(np.multiply(amplitude_B3, np.exp(phase_B1 * 1j)))

# Discard noise in the imaginary part
if np.max(imageB3.imag) < 1e-12:
    imageB3 = imageB3.real

# Display B3 and its Fourier Transform
plt.figure(figsize=(15, 10))
plt.subplot(1, 3, 1)
plt.imshow(imageB3, cmap='gray', vmin=0, vmax=256)
plt.title('Image B3 (Filtered from B1)')

plt.subplot(1, 3, 2)
plt.imshow(nf.fftshift(amplitude_B3), cmap='gray', vmin=cmin, vmax=cmax)
plt.title('Amplitude of Fourier Transform F(B3)')

plt.subplot(1, 3, 3)
plt.imshow(nf.fftshift(phase_B1), cmap='gray', vmin=dmin, vmax=dmax)
# F(B1) and F(B3) have the same phase
plt.title('Phase of Fourier Transform F(B3)')
plt.show()


