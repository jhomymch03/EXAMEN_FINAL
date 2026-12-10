import { useState } from 'react'

export default function App() {
  const [count, setCount] = useState(0)

  return (
    <main className="page">
      <header><a className="brand" href="/">TDC<span>/</span>13</a><span>PROYECTO DE SISTEMAS II</span></header>
      <section className="hero" aria-labelledby="title">
        <p className="eyebrow">REACT · DOCKER · GITHUB ACTIONS</p>
        <h1 id="title">Una idea local.<br /><span>Lista para la nube.</span></h1>
        <p className="description">Una página sencilla para demostrar un proceso automatizado de pruebas, construcción y publicación.</p>
        <div className="flow" aria-label="Flujo de entrega">
          <span>01 · Código</span><span>02 · Pruebas</span><span>03 · Imagen</span><span>04 · Despliegue</span>
        </div>
      </section>
      <section className="demo" aria-labelledby="demo-title">
        <div><p className="eyebrow">PRUEBA INTERACTIVA</p><h2 id="demo-title">Comprueba que funciona</h2><p>Cada clic actualiza el estado de React.</p></div>
        <div className="controls">
          <output aria-label="Contador" aria-live="polite">{count}</output>
          <button onClick={() => setCount(value => value + 1)}>Incrementar</button>
          <button className="secondary" onClick={() => setCount(0)}>Reiniciar</button>
        </div>
      </section>
      <footer><span>TDC-13-EX</span><span>De un commit a una imagen reproducible.</span></footer>
    </main>
  )
}
