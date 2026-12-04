public class GameObject {
    Transform transform;
    Mesh mesh;
    String name;
    Shader shader;

    GameObject() {
        transform = new Transform();
    }

    GameObject(String fname) {
        transform = new Transform();
        setMesh(fname);
        String[] sn = fname.split("\\\\");
        name = sn[sn.length - 1].substring(0, sn[sn.length - 1].length() - 4);
        shader = new Shader(new DepthVertexShader(), new DepthFragmentShader());
    }

    void reset() {
        transform.position.setZero();
        transform.rotation.setZero();
        transform.scale.setOnes();
    }

    void setMesh(String fname) {
        mesh = new Mesh(fname);
    }

    void Draw() {
        Matrix4 MVP = main_camera.Matrix().mult(localToWorld());
        for (int i=0; i<mesh.triangles.size(); i++) {
            Triangle triangle = mesh.triangles.get(i);
            Vector3[] position = triangle.verts;
            Vector4[] gl_Position = shader.vertex.main(new Object[]{position}, new Object[]{MVP});
            Vector3[] s_Position = new Vector3[3];
            for (int j = 0; j<gl_Position.length; j++) {
                s_Position[j] = gl_Position[j].homogenized();
            }
            Vector3[] boundbox = findBoundBox(s_Position);
            float minX = map(min( max(boundbox[0].x, -1.0 ), 1.0), -1.0, 1.0, 0.0, renderer_size.z - renderer_size.x);
            float maxX = map(min( max(boundbox[1].x, -1.0 ), 1.0), -1.0, 1.0, 0.0, renderer_size.z - renderer_size.x);
            float minY = map(min( max(boundbox[0].y, -1.0 ), 1.0), -1.0, 1.0, 0.0, renderer_size.w - renderer_size.y);
            float maxY = map(min( max(boundbox[1].y, -1.0 ), 1.0), -1.0, 1.0, 0.0, renderer_size.w - renderer_size.y);
            
            for (int y = int(minY); y < maxY; y++) {
                for (int x = int(minX); x < maxX; x++) {
                    float rx=map(x, 0.0 , renderer_size.z - renderer_size.x, -1, 1);
                    float ry=map(y, 0.0, renderer_size.w - renderer_size.y, -1, 1);
                    if (!pnpoly(rx, ry, s_Position)) continue;
                    int index = y * int(renderer_size.z - renderer_size.x) + x;
                    
                    float z = getDepth(rx, ry, s_Position );
                    Vector4 c = shader.fragment.main(new Object[]{new Vector3(rx, ry, z)});
                    
                    if (GH_DEPTH[index] > z) {
                        GH_DEPTH[index] = z;
                        renderBuffer.pixels[index] = color(c.x * 255, c.y*255, c.z*255);
                    }
                }
            }
        }        
        update();
    }

    void update() {
    }
    
        float clipDistance(Vector4 p, int plane) {
        switch (plane) {
            case 0: return p.w + p.x; // Left
            case 1: return p.w - p.x; // Right
            case 2: return p.w + p.y; // Bottom
            case 3: return p.w - p.y; // Top
            case 4: return p.w + p.z; // Near
            case 5: return p.w - p.z; // Far
        }
        return 0.0f;
    }
      Vector4 interpolateClip(Vector4 A, Vector4 B, float t) {
        return new Vector4(
            A.x + t * (B.x - A.x),
            A.y + t * (B.y - A.y),
            A.z + t * (B.z - A.z),
            A.w + t * (B.w - A.w)
        );
    }
    void clipAndDrawLine(Vector4 A, Vector4 B) {

    for (int plane = 0; plane < 6; plane++) {

        float dA = clipDistance(A, plane);
        float dB = clipDistance(B, plane);

        // Both endpoints are outside
        if (dA < 0 && dB < 0) {
            return;
        }

        // One endpoint is outside
        if (dA < 0 || dB < 0) {

            float t = dA / (dA - dB);

            Vector4 I = interpolateClip(A, B, t);

            if (dA < 0) {
                A = I;
            } else {
                B = I;
            }
        }
    }

    // Prevent division by zero
    if (A.w <= 0.0f || B.w <= 0.0f) {
        return;
    }

    // Perspective division
    Vector3 p0 = A.homogenized();
    Vector3 p1 = B.homogenized();

    // Viewport transformation
    float x0 = map(p0.x, -1, 1,
                   renderer_size.x, renderer_size.z);
    float y0 = map(p0.y, -1, 1,
                   renderer_size.y, renderer_size.w);

    float x1 = map(p1.x, -1, 1,
                   renderer_size.x, renderer_size.z);
    float y1 = map(p1.y, -1, 1,
                   renderer_size.y, renderer_size.w);

    CGLine(x0, y0, x1, y1);
}

    void debugDraw() {
    Matrix4 MVP = main_camera.Matrix().mult(localToWorld());

    for (int i = 0; i < mesh.triangles.size(); i++) {

        Triangle triangle = mesh.triangles.get(i);
        Vector4[] clip_pos = new Vector4[3];

        // MVP transformation
        for (int j = 0; j < 3; j++) {
            clip_pos[j] = MVP.mult(
                triangle.verts[j].getVector4(1.0f)
            );
        }

        Vector4 A = clip_pos[0];
        Vector4 B = clip_pos[1];
        Vector4 C = clip_pos[2];

        // Backface Culling in homogeneous coordinates
        float facing =
              A.x * (B.y * C.w - B.w * C.y)
            - A.y * (B.x * C.w - B.w * C.x)
            + A.w * (B.x * C.y - B.y * C.x);

        if (facing <= 0.0f) {
            continue;
        }

        // Clip and draw three edges
        clipAndDrawLine(A, B);
        clipAndDrawLine(B, C);
        clipAndDrawLine(C, A);
    }
}

    String getGameObjectName() {
        return name;
    }

    Matrix4 localToWorld() {
        // TODO HW3
        // You need to calculate the model Matrix here.

        return Matrix4.Trans(transform.position).mult(Matrix4.RotZ(transform.rotation.z)).mult(Matrix4.RotY(transform.rotation.y)).mult(Matrix4.RotX(transform.rotation.x)).mult(Matrix4.Scale(transform.scale));
       
    }

    Matrix4 worldToLocal() {
        return Matrix4.Scale(transform.scale.inv()).mult(Matrix4.RotZ(-transform.rotation.z))
                .mult(Matrix4.RotX(-transform.rotation.x)).mult(Matrix4.RotY(-transform.rotation.y))
                .mult(Matrix4.Trans(transform.position.mult(-1)));
    }

    Vector3 forward() {
        return (Matrix4.RotZ(transform.rotation.z).mult(Matrix4.RotX(transform.rotation.y))
                .mult(Matrix4.RotY(transform.rotation.x)).zAxis()).mult(-1);
    }
}
