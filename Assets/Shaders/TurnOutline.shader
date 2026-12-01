Shader "Poker/UI/Turn Outline"
{
    Properties
    {
        [PerRendererData] _MainTex ("Character", 2D) = "white" {}
        _OutlineColor ("Outline Color", Color) = (1.0, 1.0, 1.0, 1)
        _OutlineWidth ("Outline Width (screen pixels)", Range(1, 8)) = 3
    }

    SubShader
    {
        Tags { "Queue"="Transparent" "RenderType"="Transparent" "IgnoreProjector"="True" }
        Cull Off
        ZWrite Off
        ZTest [unity_GUIZTestMode]
        Blend One OneMinusSrcAlpha

        Pass
        {
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #pragma target 3.0
            #include "UnityCG.cginc"

            struct VertexData
            {
                float4 vertex : POSITION;
                fixed4 color : COLOR;
                float2 uv : TEXCOORD0;
            };

            struct Varyings
            {
                float4 position : SV_POSITION;
                fixed4 color : COLOR;
                float2 uv : TEXCOORD0;
            };

            sampler2D _MainTex;
            fixed4 _OutlineColor;
            float _OutlineWidth;

            Varyings vert(VertexData input)
            {
                Varyings output;
                output.position = UnityObjectToClipPos(input.vertex);
                output.uv = input.uv;
                output.color = input.color;
                return output;
            }

            float CharacterAlpha(float2 uv)
            {
                // The octopus touches the texture border. Treat space beyond it as transparent.
                float2 inside = step(0, uv) * step(uv, 1);
                return tex2D(_MainTex, uv).a * inside.x * inside.y;
            }

            fixed4 frag(Varyings input) : SV_Target
            {
                float2 uv = input.uv;
                float2 dx = ddx(uv) * _OutlineWidth;
                float2 dy = ddy(uv) * _OutlineWidth;
                float2 diagonalA = (dx + dy) * 0.7071;
                float2 diagonalB = (dx - dy) * 0.7071;
                fixed4 sprite = tex2D(_MainTex, uv);
                float interior = min(CharacterAlpha(uv + dx), CharacterAlpha(uv - dx));
                interior = min(interior, min(CharacterAlpha(uv + dy), CharacterAlpha(uv - dy)));
                interior = min(interior, min(CharacterAlpha(uv + diagonalA), CharacterAlpha(uv - diagonalA)));
                interior = min(interior, min(CharacterAlpha(uv + diagonalB), CharacterAlpha(uv - diagonalB)));

                float rim = saturate(sprite.a - interior) * _OutlineColor.a;
                fixed3 rgb = sprite.rgb * input.color.rgb * (sprite.a - rim) + _OutlineColor.rgb * rim;
                return fixed4(rgb, sprite.a) * input.color.a;
            }
            ENDCG
        }
    }
}
