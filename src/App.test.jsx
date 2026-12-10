import { render, screen } from '@testing-library/react'
import userEvent from '@testing-library/user-event'
import { describe, expect, it } from 'vitest'
import App from './App.jsx'

describe('Página React', () => {
  it('presenta el título y las cuatro etapas de entrega', () => {
    render(<App />)
    expect(screen.getByRole('heading', { level: 1 })).toHaveTextContent('Una idea local.')
    expect(screen.getByRole('heading', { level: 1 })).toHaveTextContent('Lista para la nube.')
    expect(screen.getByLabelText('Flujo de entrega').children).toHaveLength(4)
  })

  it('incrementa el contador en cada clic', async () => {
    const user = userEvent.setup()
    render(<App />)
    expect(screen.getByLabelText('Contador')).toHaveTextContent(/^0$/)
    await user.click(screen.getByRole('button', { name: 'Incrementar' }))
    await user.click(screen.getByRole('button', { name: 'Incrementar' }))
    expect(screen.getByLabelText('Contador')).toHaveTextContent(/^2$/)
  })

  it('reinicia el contador después de incrementarlo', async () => {
    const user = userEvent.setup()
    render(<App />)
    await user.click(screen.getByRole('button', { name: 'Incrementar' }))
    await user.click(screen.getByRole('button', { name: 'Reiniciar' }))
    expect(screen.getByLabelText('Contador')).toHaveTextContent(/^0$/)
  })
})
