import { describe, it, expect } from 'vitest';
import { render, screen } from '@testing-library/react';
import App from '../App';

describe('App Component', () => {
  it('renders without crashing', () => {
    render(<App />);
    expect(screen.getByText(/BMI/i)).toBeInTheDocument();
  });

  it('has main application title', () => {
    render(<App />);
    const titleElement = screen.getByText(/Health Tracker/i);
    expect(titleElement).toBeInTheDocument();
  });
});
