public class Camera {
    Matrix4 projection = new Matrix4();
    Matrix4 worldView = new Matrix4();
    int wid;
    int hei;
    float near;
    float far;
    Transform transform;

    Camera() {
        wid = 256;
        hei = 256;
        worldView.makeIdentity();
        projection.makeIdentity();
        transform = new Transform();
    }

    Matrix4 inverseProjection() {
        Matrix4 invProjection = Matrix4.Zero();
        float a = projection.m[0];
        float b = projection.m[5];
        float c = projection.m[10];
        float d = projection.m[11];
        float e = projection.m[14];
        invProjection.m[0] = 1.0f / a;
        invProjection.m[5] = 1.0f / b;
        invProjection.m[11] = 1.0f / e;
        invProjection.m[14] = 1.0f / d;
        invProjection.m[15] = -c / (d * e);
        return invProjection;
    }

    Matrix4 Matrix() {
        return projection.mult(worldView);
    }

    void setSize(int w, int h, float n, float f) {
        wid = w;
        hei = h;
        near = n;
        far = f;
        
        // TODO HW3
        // This function takes four parameters, which are 
        // the width of the screen, the height of the screen
        // the near plane and the far plane of the camera.
        // Where GH_FOV has been declared as a global variable.
        // Finally, pass the result into projection matrix.
        
        projection = Matrix4.Identity();
        float aspect_ratio = (float) wid / (float) hei;
        float B = 1.0f / tan(radians(GH_FOV / 2.0f));
        float A = B / aspect_ratio;
        float C = -1.0f * (f + n) / (f - n);
        float D = -2.0f * (f * n) / (f - n);
        int E = -1;
        projection.m[0] = A;
        projection.m[5] = B;
        projection.m[10] = C;
        projection.m[11] = D;
        projection.m[14] = E;
        projection.m[15] = 0;
        
    }

    void setPositionOrientation(Vector3 pos, float rotX, float rotY) {
    
    }

    void setPositionOrientation(Vector3 pos, Vector3 lookat) {
        // TODO HW3
        // This function takes two parameters, which are the position of the camera and
        // the point the camera is looking at.
        // We uses topVector = (0,1,0) to calculate the eye matrix.
        // Finally, pass the result into worldView matrix.
        
        worldView = Matrix4.Identity();
        Vector3 topVector = new Vector3(0,1,0);
        Vector3   F = Vector3.sub(lookat, pos);
        F.normalize();
        Vector3 R = Vector3.cross(F, topVector);
        R.normalize();
        Vector3 U = Vector3.cross(R, F);
        worldView.m[0] = R.x;
        worldView.m[1] = R.y;
        worldView.m[2] = R.z;
        worldView.m[3] = -1*Vector3.dot(R, pos);
        
        worldView.m[4] = U.x;
        worldView.m[5] = U.y;
        worldView.m[6] = U.z;
        worldView.m[7] = -1*Vector3.dot(U, pos);
        
         worldView.m[8] = -1*F.x;
        worldView.m[9] = -1*F.y;
        worldView.m[10] = -1*F.z;
        worldView.m[11] = Vector3.dot(F, pos);
        
        
        
        
    }
}
