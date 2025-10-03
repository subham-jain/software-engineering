# React TypeScript Template

A modern React application template with TypeScript, Vite, and best practices.

## Features

- ⚡ **Vite** - Fast development and building
- 🔷 **TypeScript** - Type-safe development
- ⚛️ **React 18** - Latest React features
- 🎨 **Tailwind CSS** - Utility-first CSS framework
- 🧪 **Vitest** - Fast unit testing
- 📱 **Responsive Design** - Mobile-first approach
- ♿ **Accessibility** - WCAG 2.1 AA compliant
- 🔒 **Security** - Best practices implemented

## Quick Start

```bash
# Clone this template
git clone <repository-url>
cd react-typescript-template

# Install dependencies
npm install

# Start development server
npm run dev

# Build for production
npm run build

# Run tests
npm test

# Run linting
npm run lint
```

## Project Structure

```
src/
├── components/           # Reusable UI components
│   ├── common/          # Generic components
│   ├── forms/           # Form components
│   └── layout/          # Layout components
├── hooks/               # Custom React hooks
├── pages/               # Page components
├── services/            # API services
├── stores/              # State management
├── types/               # TypeScript type definitions
├── utils/               # Utility functions
└── styles/              # Global styles
```

## Available Scripts

- `npm run dev` - Start development server
- `npm run build` - Build for production
- `npm run preview` - Preview production build
- `npm run test` - Run unit tests
- `npm run test:coverage` - Run tests with coverage
- `npm run lint` - Run ESLint
- `npm run lint:fix` - Fix ESLint issues
- `npm run type-check` - Check TypeScript types

## Development Guidelines

### Component Structure
```tsx
import React from 'react';
import { ComponentProps } from './types';

export const Component: React.FC<ComponentProps> = ({ 
  title, 
  children,
  ...props 
}) => {
  return (
    <div className="component" {...props}>
      <h2>{title}</h2>
      {children}
    </div>
  );
};
```

### Custom Hooks
```tsx
import { useState, useEffect } from 'react';

export const useLocalStorage = <T>(key: string, initialValue: T) => {
  const [value, setValue] = useState<T>(() => {
    try {
      const item = window.localStorage.getItem(key);
      return item ? JSON.parse(item) : initialValue;
    } catch (error) {
      return initialValue;
    }
  });

  useEffect(() => {
    try {
      window.localStorage.setItem(key, JSON.stringify(value));
    } catch (error) {
      console.error('Error saving to localStorage:', error);
    }
  }, [key, value]);

  return [value, setValue] as const;
};
```

### Testing
```tsx
import { render, screen } from '@testing-library/react';
import { Component } from './Component';

describe('Component', () => {
  it('renders correctly', () => {
    render(<Component title="Test Title">Test Content</Component>);
    
    expect(screen.getByText('Test Title')).toBeInTheDocument();
    expect(screen.getByText('Test Content')).toBeInTheDocument();
  });
});
```

## Configuration

### Environment Variables
Create a `.env.local` file:
```env
VITE_API_URL=http://localhost:3000
VITE_APP_NAME=My React App
```

### Tailwind CSS
Customize in `tailwind.config.js`:
```js
module.exports = {
  content: ['./src/**/*.{js,ts,jsx,tsx}'],
  theme: {
    extend: {
      colors: {
        primary: '#3B82F6',
      },
    },
  },
  plugins: [],
};
```

## Deployment

### Vercel
1. Connect your GitHub repository
2. Vercel will auto-deploy on push
3. Configure environment variables in Vercel dashboard

### Netlify
1. Connect your GitHub repository
2. Build command: `npm run build`
3. Publish directory: `dist`
4. Configure environment variables

## Contributing

1. Follow the existing code structure
2. Write tests for new features
3. Ensure accessibility compliance
4. Update documentation as needed
5. Follow the commit message convention

## License

MIT License - see LICENSE file for details
