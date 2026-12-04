public void CGLine(float x1, float y1, float x2, float y2) {
    stroke(0);
    line(x1, y1, x2, y2);
}

public boolean outOfBoundary(float x, float y) {
    if (x < 0 || x >= width || y < 0 || y >= height)
        return true;
    return false;
}

public void drawPoint(float x, float y, color c) {
    int index = (int) y * width + (int) x;
    if (outOfBoundary(x, y))
        return;
    pixels[index] = c;
}

public float distance(Vector3 a, Vector3 b) {
    Vector3 c = a.sub(b);
    return sqrt(Vector3.dot(c, c));
}

boolean pnpoly(float x, float y, Vector3[] vertexes) {
    // TODO HW2
    // You need to check the coordinate p(x,v) if inside the vertexes.
    int count = 0;
  for (int i = 0; i < vertexes.length; i++) {
    Vector3 A = vertexes[i];
    Vector3 B = vertexes[(i+1) % vertexes.length ];

    if ( (A.y > y) != (B.y > y) ) {
      float intersectX = A.x + ( (y - A.y) / (B.y - A.y) * (B.x - A.x));
      if (intersectX > x) {
        count++;
      }
    }
  }
  if (count % 2 == 0) {
    return false;
  } else {
    return true;
  }
   
}

public Vector3[] findBoundBox(Vector3[] v) {    
    // TODO HW2
    // You need to find the bounding box of the vertexes v.

    Vector3 recordminV = new Vector3(1.0 / 0.0);
    Vector3 recordmaxV = new Vector3(-1.0 / 0.0);
    for (int i = 0; i < v.length; i++) {
    if (recordminV.x > v[i].x) {
      recordminV.x = v[i].x;
    }
    if (recordminV.y > v[i].y) {
      recordminV.y = v[i].y;
    }
    if (recordmaxV.x < v[i].x) {
      recordmaxV.x = v[i].x;
    }
    if (recordmaxV.y < v[i].y) {
      recordmaxV.y = v[i].y;
    }
  }
  Vector3[] result = { recordminV, recordmaxV };
  return result;
}

public Vector3[] Sutherland_Hodgman_algorithm(Vector3[] points, Vector3[] boundary) {
    ArrayList<Vector3> input = new ArrayList<Vector3>();
    ArrayList<Vector3> output = new ArrayList<Vector3>();
    for (int i = 0; i < points.length; i += 1) {
        input.add(points[i]);
    }

    // TODO HW2
    // You need to implement the Sutherland Hodgman Algorithm in this section.
    // The function you pass 2 parameter. One is the vertexes of the shape "points".
    // And the other is the vertexes of the "boundary".
    // The output is the vertexes of the polygon.
   for (int i = 0; i < boundary.length; i++) {
    output = new ArrayList<Vector3>();
    Vector3 edgeA = boundary[i];
    Vector3 edgeB = boundary[(i+1) % boundary.length];
    for (int j = 0; j < input.size(); j++){
       Vector3 S = input.get(j);
       Vector3 E = input.get((j+1) % input.size());
       
       float crossS = ((edgeB.x - edgeA.x) * (S.y - edgeA.y)) - ((edgeB.y - edgeA.y) * (S.x - edgeA.x));
       float crossE = ((edgeB.x - edgeA.x) * (E.y - edgeA.y)) - ((edgeB.y - edgeA.y) * (E.x - edgeA.x));
       
       boolean insideS = (crossS <= 0);
       boolean insideE = (crossE <= 0);
      
       
       if(insideS && insideE){
         output.add(E);
       }
       else if(insideS && !insideE){
         float t = crossS / (crossS - crossE);
         float ix = S.x + t*(E.x - S.x); 
         float iy = S.y + t*(E.y - S.y);
         float iz = S.z + t*(E.z - S.z);
         Vector3 I = new Vector3(ix, iy, iz);
         output.add(I);
       }
       else if(!insideS && !insideE){
         
       }
       else{
         float t = crossS / (crossS - crossE);
         float ix = S.x + t*(E.x - S.x); 
         float iy = S.y + t*(E.y - S.y);
         float iz = S.z + t*(E.z - S.z);
         Vector3 I = new Vector3(ix, iy, iz);
         output.add(I);
         output.add(E);
       }
       
       
    }
    input = output;
    
  }
  
    Vector3[] result = new Vector3[output.size()];
    for (int i = 0; i < result.length; i += 1) {
        result[i] = output.get(i);
    }
    return result;
}

public float getDepth(float x, float y, Vector3[] vertex) {
    // TODO HW3
    // You need to calculate the depth (z) in the triangle (vertex) based on the
    // positions x and y. and return the z value;
    Vector3 A = vertex[0];
    Vector3 B = vertex[1];
    Vector3 C = vertex[2];
    Vector3 AB = Vector3.sub(B, A);
    Vector3 AC = Vector3.sub(C, A);
    Vector3 N = Vector3.cross(AB, AC);
    if(abs(N.z) < 1e-6f){
      return Float.POSITIVE_INFINITY;
    }
    float z = A.z - ((N.x * (x - A.x) + N.y * (y - A.y)) / N.z);
    return z;
}

float[] barycentric(Vector3 P, Vector4[] verts) {

    Vector3 A = verts[0].homogenized();
    Vector3 B = verts[1].homogenized();
    Vector3 C = verts[2].homogenized();

    // TODO HW4
    // Calculate the barycentric coordinates of point P in the triangle verts using
    // the barycentric coordinate system.

    float[] result = { 0.0, 0.0, 0.0 };

    return result;
}
