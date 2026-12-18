package es.medac.sergiomitbo.gymfit;

/**
 * Clase de arranque del JAR ejecutable.
 * Si la clase main extiende de Application, Java se queja de que faltan los
 * componentes de JavaFX al lanzar el JAR con "java -jar". Por eso el JAR
 * arranca desde esta clase, que solo llama al main de App.
 */
public class Launcher {

    public static void main(String[] args) {
        App.main(args);
    }
}
