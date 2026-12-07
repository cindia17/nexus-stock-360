package cl.nexusstock.backend;

import org.junit.jupiter.api.Test;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.context.annotation.Import;

/** Verifica que la aplicación completa arranca con una base de datos real. */
@SpringBootTest
@Import(TestcontainersConfiguration.class)
class BackendApplicationTests {

    @Test
    void la_aplicacion_arranca() {
    }
}
