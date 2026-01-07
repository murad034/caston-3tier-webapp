const calculations = require('../calculations');

describe('BMI Calculations', () => {
  describe('calculateBMI', () => {
    it('calculates BMI correctly', () => {
      const result = calculations.calculateBMI(70, 175);
      expect(result).toBeCloseTo(22.86, 2);
    });

    it('returns valid BMI category for normal weight', () => {
      const bmi = calculations.calculateBMI(70, 175);
      expect(bmi).toBeGreaterThan(18.5);
      expect(bmi).toBeLessThan(25);
    });

    it('handles edge cases for underweight', () => {
      const result = calculations.calculateBMI(50, 175);
      expect(result).toBeCloseTo(16.33, 2);
    });

    it('handles edge cases for overweight', () => {
      const result = calculations.calculateBMI(90, 175);
      expect(result).toBeCloseTo(29.39, 2);
    });
  });

  describe('calculateBMR', () => {
    it('calculates BMR for male correctly', () => {
      const result = calculations.calculateBMR(70, 175, 30, 'male');
      expect(result).toBeGreaterThan(1500);
      expect(result).toBeLessThan(2000);
    });

    it('calculates BMR for female correctly', () => {
      const result = calculations.calculateBMR(60, 165, 25, 'female');
      expect(result).toBeGreaterThan(1200);
      expect(result).toBeLessThan(1600);
    });
  });

  describe('calculateCalories', () => {
    it('calculates calories for sedentary activity', () => {
      const bmr = 1500;
      const result = calculations.calculateCalories(bmr, 'sedentary');
      expect(result).toBe(1500 * 1.2);
    });

    it('calculates calories for active lifestyle', () => {
      const bmr = 1500;
      const result = calculations.calculateCalories(bmr, 'active');
      expect(result).toBe(1500 * 1.725);
    });
  });
});
