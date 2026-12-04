# 115522154_computerGraphic_HW3

## Completed Tasks
- Rotation Matrix (X, Y, Z)
- Model Matrix
- View Matrix
- Projection Matrix (Perspective Rendering)
- Depth Buffer
- Camera Control
- Backface Culling

## Bonus
- 3D Clipping (with AI assistance)

## Screenshot

| Rotation X | Rotation Y | Rotation Z |
|:---:|:---:|:---:|
| <img src="screenshots/rotation_x.png" width="250"> | <img src="screenshots/rotation_y.png" width="250"> | <img src="screenshots/rotation_z.png" width="250"> |

| Translation | Scaling | Perspective Rendering |
|:---:|:---:|:---:|
| <img src="screenshots/translation.png" width="250"> | <img src="screenshots/scaling.png" width="250"> | <img src="screenshots/perspective.png" width="250"> |

| Depth Buffer | Camera Control |
|:---:|:---:|
| <img src="screenshots/depth_buffer.png" width="350"> | <img src="screenshots/camera_control.png" width="350"> |

| Before Backface Culling | After Backface Culling |
|:---:|:---:|
| <img src="screenshots/before_backface_culling.png" width="350"> | <img src="screenshots/after_backface_culling.png" width="350"> |

### Bonus: 3D Clipping

| Before 3D Clipping | After 3D Clipping |
|:---:|:---:|
| <img src="screenshots/before_3d_clipping.png" width="350"> | <img src="screenshots/after_3d_clipping.png" width="350"> |

## Implementation

### Transformation Matrix

| Transformation | Method |
|---|---|
| Model Matrix | Translation, Rotation, and Scaling Matrices |
| View Matrix | Camera Position, Forward, Right, and Up Vectors |
| Projection Matrix | Perspective Projection |

#### Rotation Matrix

I reused the rotation matrix functions from HW2. In HW3, I applied rotation around all three axes instead of only the Z axis. I used `sin()` and `cos()` to calculate the values in the rotation matrices.

#### Model Matrix

In `localToWorld()`, I combined the translation, rotation, and scaling matrices to transform the vertices from local space to world space.

The model matrix is calculated in the following order:

`M = T * Rz * Ry * Rx * S`

This allows the model to be moved, rotated, and scaled in the Inspector.

#### View Matrix

In `setPositionOrientation()`, I first calculate the forward vector by subtracting the camera position from the look-at position. Then, I use the cross product to calculate the right and up vectors.

I use these vectors and the dot products with the camera position to construct the view matrix. This transforms the vertices from world space to camera space.

#### Projection Matrix

In `setSize()`, I calculate the aspect ratio using the width and height of the rendering area. I also use `GH_FOV`, the near plane, and the far plane to construct the perspective projection matrix.

I use `radians()` to convert the field of view from degrees to radians before calculating the tangent of half the angle.

After perspective division, the projected coordinates are converted to Normalized Device Coordinates (NDC). Objects closer to the camera appear larger, while objects farther away appear smaller.

### Depth Buffer

In `getDepth()`, I calculate the depth of a point inside a triangle using the plane equation.

First, I calculate two edge vectors using the three vertices of the triangle. Then, I use the cross product to calculate the normal vector of the plane.

I calculate the z coordinate using the given x and y coordinates and the normal vector. If the z component of the normal vector is close to zero, I return `Float.POSITIVE_INFINITY` to avoid division by zero and prevent the invalid depth from passing the depth test.

The existing depth buffer compares the calculated depth with the stored depth to determine which pixel should be visible.

### Camera Control

I implemented keyboard control in `cameraControl()` using `keyPressed` and `key`.

| Key | Function |
|---|---|
| W / S | Move forward / backward |
| A / D | Move along the horizontal axis |
| Q / E | Move down / up |

I update both `cam_position` and `lookat` by the same amount to keep the viewing direction unchanged. Then, I call `setPositionOrientation()` to update the view matrix.

### Backface Culling

In `debugDraw()`, I use the cross product of two triangle edges to determine the winding order of the projected vertices.

I check the sign of the z component of the cross product to determine whether the triangle is facing the camera. If the triangle is back-facing or degenerate, I use `continue` to skip drawing it.

This removes the edges of back-facing triangles from the wireframe view.

### Bonus: 3D Clipping

For the bonus task, I used homogeneous line clipping to keep wireframe line segments inside the clipping space.

I check each line segment against six clipping planes: left, right, bottom, top, near, and far. There are three main cases:

- Both endpoints are inside: keep the line segment.
- Both endpoints are outside the same clipping plane: discard the line segment.
- One endpoint is outside: calculate the intersection and replace the outside endpoint.

I use linear interpolation to calculate the intersection in homogeneous coordinates (x, y, z, w). After clipping against all six planes, I perform perspective division and map the remaining endpoints to the canvas before drawing the line.

This prevents wireframe edges from extending outside the visible clipping region. The bonus implementation was developed with AI assistance.

## How to Run

1. Open `HW3.pde` in Processing with the other project files in the same sketch folder.
2. Click Run and use the model loading control to select an `.obj` file.
3. Select a model in the Hierarchy and use the Inspector to change its position, rotation, and scale.
4. Use W, A, S, D, Q, and E to move the camera.
5. Use the debug display to inspect the wireframe, backface culling, and 3D clipping.

## Notes

- Complex OBJ models with many triangles may run more slowly because the project uses software rendering.
- Depth buffer rendering and all six clipping boundaries still need final visual verification.

## LLM Assistance

I used ChatGPT to help me understand the model, view, and projection matrices, the plane equation for depth calculation, camera control, and backface culling. It also helped me debug code issues and improve the English descriptions and organization of this README.md.

For the Bonus: 3D Clipping task, I used ChatGPT to assist with the implementation, including the clipping code, the six clipping planes, and the intersection formulas. The bonus code was AI-assisted rather than written entirely by myself.

I worked through the required tasks step by step and tested the project in Processing. Final verification of the remaining rendering issues is still needed.
