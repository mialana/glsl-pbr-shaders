#version 330 core

uniform vec3 u_CamPos;

// PBR material attributes
uniform vec3  u_Albedo;
uniform float u_Metallic;
uniform float u_Roughness;
uniform float u_AmbientOcclusion;

// Varyings
in vec3 fs_Pos;
in vec3 fs_Nor;
out vec4 out_Col;

// Point lights
const vec3 light_pos[4] = vec3[](vec3(-10, 10, 10),
                                 vec3(10, 10, 10),
                                 vec3(-10, -10, 10),
                                 vec3(10, -10, 10));

const vec3 light_col[4] = vec3[](vec3(300.f, 300.f, 300.f),
                                 vec3(300.f, 300.f, 300.f),
                                 vec3(300.f, 300.f, 300.f),
                                 vec3(300.f, 300.f, 300.f));

const float PI = 3.14159f;

void main()
{
    out_Col = vec4(1.f, 0.f, 1.f, 1.f);
}
