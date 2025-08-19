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
const float INV_PI = 0.318310155f;

vec3 reinhardOp(vec3 Lo)
{
    return Lo / (Lo + vec3(1.f));
}

vec3 gammaCorrect(vec3 Lo)
{
    return pow(Lo, vec3(1.f / 2.2f));
}

float TrowbridgeReitzGGX(float roughness, vec3 normal, vec3 halfVec)
{
    float alpha = roughness * roughness;
    float numerator = alpha * alpha;

    float normalDotHalfVec = max(dot(normal, halfVec), 0.f);

    float denominatorRoot = ((normalDotHalfVec * normalDotHalfVec) * (alpha * alpha - 1.f) + 1.f);
    float denominator = PI * denominatorRoot * denominatorRoot;

    return numerator / denominator;
}

vec3 FresnelSchlick(float cosTheta, vec3 R, float roughness)
{
    return R + (max(vec3(1.f - roughness), R) - R) * pow(1.f - cosTheta, 5.f);
}

float GeometrySchlick(float w, float roughness)
{
    float k = ((roughness + 1.f) * (roughness + 1.f)) / 8.f;

    return w / (w * (1.f - k) + k);
}

float GeometrySmith(vec3 wo, vec3 wi, vec3 normal, float roughness)
{
    float k = ((roughness + 1.f) * (roughness + 1.f)) / 8.f;

    return GeometrySchlick(max(dot(normal, wo), 0.f), roughness) * GeometrySchlick(max(dot(normal, wi), 0.f), roughness);
}

void main()
{
    // Normalize surface normal and view direction
    vec3 normal = normalize(fs_Nor);
    vec3 wo = normalize(u_CamPos - fs_Pos);

    vec3 albedo = u_Albedo;
    float metallicness = u_Metallic;
    float roughness = u_Roughness;

    vec3 baseReflectance = mix(vec3(0.04), albedo, metallicness);

    // total outgoing radiance
    vec3 Lo = vec3(0.f);
    for (int i = 0; i < light_pos.length(); i++)
    {
        vec3 irradiance = light_col[i];
        vec3 l_pos = light_pos[i];

        vec3 diff = l_pos - fs_Pos;
        // Calculate light direction and half vector
        vec3 wi = normalize(diff);
        vec3 wh = normalize(wo + wi);

        float attenuation = 1.f / dot(diff, diff);
        vec3 radiance = irradiance * attenuation;

        float D = TrowbridgeReitzGGX(roughness, normal, wh);
        vec3 F  = FresnelSchlick(max(dot(wh, wo), 0.f), baseReflectance, roughness);
        float G = GeometrySmith(wo, wi, normal, roughness);

        vec3 f_cook_torrance = (D * G * F) / (4.f * max(dot(normal, wo), 0.f) * max(dot(normal, wi), 0.f) + 0.0001);

        vec3 ks = F;
        vec3 kd = vec3(1.f) - ks;
        kd *= (1.f - metallicness); // Metal doesn't technically reflect light outside its Fresnel term

        vec3 f_lambert = albedo * INV_PI;

        vec3 f = kd * f_lambert + f_cook_torrance;
        Lo += f * radiance * max(dot(wi, normal), 0.f);
        // Since they’re point lights, our PDF is 1.0

    }

    Lo = reinhardOp(Lo);
    Lo = gammaCorrect(Lo);

    out_Col = vec4(Lo, 1.f);
}
