using UnityEngine;
using UnityEngine.SceneManagement;

public class MenuPrincipal : MonoBehaviour
{
    public string cenaDoJogo = "Main";

    public void Jogar()
    {
        SceneManager.LoadScene(cenaDoJogo);
    }

    public void Sair()
    {
#if UNITY_EDITOR
        UnityEditor.EditorApplication.isPlaying = false;   // no editor, só para o Play
#else
        Application.Quit();
#endif
    }
}