# WebGPU RayMarching Simulator

A real-time 3D rendering engine built with **WebGPU** and **WGSL** (WebGPU Shading Language). This project demonstrates the capabilities of **Ray Marching** combined with **Signed Distance Functions (SDFs)** to generate procedural geometry, dynamic lighting, and physics simulations directly in the browser.

## Live Demo

[**View the Live Demo on GitHub Pages**](https://alexlp05.github.io/raymarching-simulator/)
*(Note: Replace the link above with your actual GitHub Pages URL if different)*

## Project Overview

Unlike traditional rasterization rendering (which uses triangles and vertices), this engine uses **Ray Marching**. The scene is defined mathematically using Signed Distance Functions (SDFs). This approach allows for:

* **Infinite resolution** on geometry.

* **Constructive Solid Geometry (CSG)** operations, such as smooth blending.

* **Volumetric effects** like soft shadows and fog without expensive pre-computation.

The application includes a JavaScript-based orchestration layer that manages the WebGPU device, handles user input, and injects data structures into the shaders dynamically.

## Key Features

### 1. Advanced Geometry & SDFs

The engine supports heterogeneous geometric primitives defined purely by mathematics:

* **Spheres**

* **Boxes**

* **Tori (Donuts)**

### 2. Fluid Matter Fusion (Metaballs)

Objects in the scene interact using a **Smooth Minimum (`smin`)** function. Instead of rigid intersections, objects blend together when close, simulating liquid properties (metaballs) or organic matter.

### 3. Physics & Collision System

A custom, lightweight physics engine runs on the CPU:

* **Kinematics:** Objects have velocity and respond to updates every frame.

* **Boundary Constraints:** Objects are contained within a defined bounding volume, bouncing off invisible walls and the floor.

* **Height Constraint:** The ceiling logic forces objects to stay within the camera's viewport for better visibility.

### 4. Rendering Techniques

* **Soft Shadows:** Real-time penumbra calculation based on the distance to occluders.

* **Phong/Lambertian Lighting:** Dynamic light source interaction.

* **Distance Fog:** Adds depth to the scene by fading distant objects.

### 5. Interactivity & Tooling

* **3D Picking:** Implements CPU-side raycasting to allow users to click and select specific objects in the 3D scene.

* **Real-time Inspector:** A dynamic UI panel allows for the modification of object properties (position, size, color) on the fly.

* **Hot-Reloading:** The shader code can be edited and recompiled instantly within the application.

## Technical Architecture

This project solves the common issue of code duplication between CPU (JavaScript) and GPU (WGSL) through a **Data Injection Pattern**:

1. **Single Source of Truth:** Data structures (`Uniforms`, `SceneData`) are defined as string templates in JavaScript.

2. **Automatic Injection:** When the application starts or recompiles, the engine injects these structures into the WGSL shader code.

3. **Memory Alignment:** The engine handles the specific memory padding and alignment requirements of the WebGPU `std140` layout automatically.

## Controls

| Input | Action |
| :--- | :--- |
| **Left Click + Drag** | Orbit the camera around the scene center |
| **Left Click (Object)** | Select an object to inspect its properties |
| **WASD / ZQSD** | Move the camera position (Forward, Left, Back, Right) |
| **"Animate" Checkbox** | Toggle the physics simulation on/off |
| **UI Sliders** | Modify the radius, size, or position of the selected object |

## Local Development

To run this project locally, you need a web server because WebGPU security policies restrict `file://` protocol access.

1. **Clone the repository:**

   ```bash
   git clone [https://github.com/alexlp05/raymarching-simulator.git](https://github.com/alexlp05/raymarching-simulator.git)
   cd raymarching-simulator

   # Start a local server

Choose one of the following methods to run the project locally:

* **Python:**
    ```bash
    python -m http.server
    ```

* **Node.js:**
    ```bash
    npx http-server
    ```

* **VS Code:**
    Use the **"Live Server"** extension.

## Access the app
Open [http://localhost:8000](http://localhost:8000) in a WebGPU-compatible browser:
* Chrome
* Edge
* Firefox Nightly

---

## Requirements
* A GPU compatible with DirectX 12, Vulkan, or Metal.
* A browser with **WebGPU enabled**.

> **Note:** Project created for educational purposes to explore the future of web graphics.